#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  echo "Usage: $0 HALIUM_INITRAMFS.gz EARLY_VENDOR_RAMDISK MODULES_LOAD KERNEL_RELEASE OUTPUT.gz" >&2
  exit 2
}
[[ $# -eq 5 ]] || usage

HALIUM_INITRAMFS="$1"
EARLY_VENDOR_RAMDISK="$2"
MODULES_LOAD="$3"
KERNEL_RELEASE="$4"
OUTPUT="$5"

for tool in gzip lz4 xz zstd cpio depmod modprobe modinfo file find sort mktemp; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Required tool is missing: $tool" >&2
    exit 2
  }
done
for input in "$HALIUM_INITRAMFS" "$EARLY_VENDOR_RAMDISK" "$MODULES_LOAD"; do
  [[ -s "$input" ]] || {
    echo "Required input is missing or empty: $input" >&2
    exit 2
  }
done

kmi_from_release() {
  local release="$1"
  if [[ "$release" =~ ^([0-9]+\.[0-9]+)\.[0-9]+-(android[0-9]+-[0-9]+)- ]]; then
    printf '%s-%s\n' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
  else
    return 1
  fi
}

KERNEL_KMI="$(kmi_from_release "$KERNEL_RELEASE")" || {
  echo "Cannot extract Android KMI from kernel release: $KERNEL_RELEASE" >&2
  exit 1
}

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
INITRD="$WORK/initrd"
EARLY="$WORK/early"
mkdir -p "$INITRD" "$EARLY" "$(dirname "$OUTPUT")"

gzip -t "$HALIUM_INITRAMFS"
gzip -dc "$HALIUM_INITRAMFS" | (
  cd "$INITRD"
  sudo cpio -idm --quiet --no-absolute-filenames
)

# vendor_kernel_boot ramdisk fragments may be LZ4, gzip, XZ, Zstandard,
# or an already-decompressed CPIO archive.
EARLY_TYPE="$(file -b "$EARLY_VENDOR_RAMDISK")"
case "$EARLY_TYPE" in
  *LZ4*) lz4 -dc "$EARLY_VENDOR_RAMDISK" > "$WORK/early.cpio" ;;
  *gzip*) gzip -dc "$EARLY_VENDOR_RAMDISK" > "$WORK/early.cpio" ;;
  *XZ*) xz -dc "$EARLY_VENDOR_RAMDISK" > "$WORK/early.cpio" ;;
  *Zstandard*) zstd -q -d -c "$EARLY_VENDOR_RAMDISK" > "$WORK/early.cpio" ;;
  *cpio*|*archive*) cp "$EARLY_VENDOR_RAMDISK" "$WORK/early.cpio" ;;
  *)
    echo "Unsupported early vendor ramdisk format: $EARLY_TYPE" >&2
    exit 1
    ;;
esac
cpio -t < "$WORK/early.cpio" > "$WORK/early-cpio-list.txt"
(
  cd "$EARLY"
  sudo cpio -idm --quiet --no-absolute-filenames < "$WORK/early.cpio"
)

MODULES_BASE="$EARLY/lib/modules"
[[ -d "$MODULES_BASE" ]] || {
  echo "Early vendor ramdisk has no /lib/modules tree." >&2
  exit 1
}

mapfile -t MODULES_VERSION_DIRS < <(
  find "$MODULES_BASE" -mindepth 1 -maxdepth 1 -type d -print | sort
)
if [[ ${#MODULES_VERSION_DIRS[@]} -eq 1 ]]; then
  MODULES_SOURCE_DIR="${MODULES_VERSION_DIRS[0]}"
  MODULES_VERSION="$(basename "$MODULES_SOURCE_DIR")"
  MODULES_KMI="$(kmi_from_release "$MODULES_VERSION")" || {
    echo "Cannot extract Android KMI from early module directory: $MODULES_VERSION" >&2
    exit 1
  }
elif [[ ${#MODULES_VERSION_DIRS[@]} -eq 0 ]] && find "$MODULES_BASE" -maxdepth 1 -type f -name '*.ko*' -print -quit | grep -q .; then
  # CP1A.260505.005 uses a flat /lib/modules tree in vendor_kernel_boot.
  # Use the built kernel release as the module directory key; every module's
  # own vermagic below is still checked against the kernel's Android KMI.
  MODULES_SOURCE_DIR="$MODULES_BASE"
  MODULES_VERSION="$KERNEL_RELEASE"
  MODULES_KMI="$KERNEL_KMI"
else
  echo "Unsupported early module tree under $MODULES_BASE." >&2
  printf 'versioned directories: %s\n' "${MODULES_VERSION_DIRS[*]:-none}" >&2
  exit 1
fi
[[ "$MODULES_KMI" == "$KERNEL_KMI" ]] || {
  echo "Android KMI mismatch: kernel=$KERNEL_RELEASE ($KERNEL_KMI), early modules=$MODULES_VERSION ($MODULES_KMI)" >&2
  exit 1
}

mapfile -t EARLY_MODULES < <(
  find "$MODULES_SOURCE_DIR" -type f \( -name '*.ko' -o -name '*.ko.xz' -o -name '*.ko.zst' \) -print | sort
)
module_count="${#EARLY_MODULES[@]}"
[[ "$module_count" -gt 0 ]] || {
  echo "The early vendor ramdisk module directory contains no kernel modules." >&2
  exit 1
}

: > "$WORK/early-module-vermagic.tsv"
for module in "${EARLY_MODULES[@]}"; do
  inspect_module="$module"
  temporary_module=""
  case "$module" in
    *.ko.xz)
      temporary_module="$(mktemp "$WORK/module.XXXXXX.ko")"
      xz -dc "$module" > "$temporary_module"
      inspect_module="$temporary_module"
      ;;
    *.ko.zst)
      temporary_module="$(mktemp "$WORK/module.XXXXXX.ko")"
      zstd -q -d -c "$module" > "$temporary_module"
      inspect_module="$temporary_module"
      ;;
  esac

  vermagic="$(modinfo -F vermagic "$inspect_module")" || {
    echo "Could not read vermagic: $module" >&2
    exit 1
  }
  module_release="${vermagic%% *}"
  module_kmi="$(kmi_from_release "$module_release")" || {
    echo "Cannot extract Android KMI from module vermagic: $module ($vermagic)" >&2
    exit 1
  }
  [[ "$module_kmi" == "$KERNEL_KMI" ]] || {
    echo "Android KMI mismatch: kernel=$KERNEL_RELEASE ($KERNEL_KMI), module=$module ($vermagic; $module_kmi)" >&2
    exit 1
  }
  printf '%s\t%s\n' "${module#"$MODULES_SOURCE_DIR"/}" "$vermagic" >> "$WORK/early-module-vermagic.tsv"
  [[ -z "$temporary_module" ]] || rm -f "$temporary_module"
done

# Validate every modules.load entry against the exact early ramdisk contents.
while IFS= read -r entry || [[ -n "$entry" ]]; do
  entry="${entry%$'\r'}"
  [[ -z "$entry" || "$entry" == "#"* ]] && continue
  entry="${entry#./}"
  [[ -f "$MODULES_SOURCE_DIR/$entry" ]] || {
    echo "modules.load entry is absent from the early vendor ramdisk: $entry" >&2
    exit 1
  }
done < "$MODULES_LOAD"

DEST="$INITRD/lib/modules"
mkdir -p "$DEST/$MODULES_VERSION"
cp -a "$MODULES_SOURCE_DIR/." "$DEST/$MODULES_VERSION/"

# Flatten the module tree expected by Halium's load_kernel_modules helper.
shopt -s dotglob nullglob
for item in "$DEST/$MODULES_VERSION"/*; do
  mv -f "$item" "$DEST/"
done
rmdir "$DEST/$MODULES_VERSION"
ln -sfn . "$DEST/$KERNEL_RELEASE"

# Rebuild depmod metadata after flattening so modules.dep paths point at the
# actual files. The version symlink mirrors the release used by uname -r.
depmod -a -b "$INITRD" "$KERNEL_RELEASE"

# Convert the Google module paths into module names and keep load order.
: > "$DEST/modules.load"
while IFS= read -r entry || [[ -n "$entry" ]]; do
  entry="${entry%$'\r'}"
  [[ -z "$entry" || "$entry" == "#"* ]] && continue
  name="${entry##*/}"
  name="${name%%.ko*}"
  name="${name//-/_}"
  [[ -n "$name" ]] || {
    echo "Could not derive a module name from modules.load entry: $entry" >&2
    exit 1
  }
  printf '%s\n' "$name" >> "$DEST/modules.load"
done < "$MODULES_LOAD"

[[ -s "$DEST/modules.load" ]] || {
  echo "The generated top-level /lib/modules/modules.load is empty." >&2
  exit 1
}
UFS_CORE_MODULE=""
for candidate in ufs_exynos_gs ufs_exynos_core; do
  if grep -Eq "^$candidate$" "$DEST/modules.load"; then
    UFS_CORE_MODULE="$candidate"
    break
  fi
done
[[ -n "$UFS_CORE_MODULE" ]] || {
  echo "No supported UFS core module (ufs-exynos-gs or ufs-exynos-core) is listed in modules.load." >&2
  exit 1
}
grep -Eq '^fips140

# Verify modprobe resolves every requested early module with the final paths.
while IFS= read -r module; do
  [[ -z "$module" || "$module" == "#"* ]] && continue
  modprobe -d "$INITRD" -S "$KERNEL_RELEASE" -n "$module" >/dev/null || {
    echo "modprobe cannot resolve early module: $module" >&2
    exit 1
  }
done < "$DEST/modules.load"

find "$DEST" -type f -name 'modules.dep' -print -quit | grep -q . || {
  echo "depmod did not create modules.dep in the flattened module tree." >&2
  exit 1
}

tmp_output="$OUTPUT.tmp"
(
  cd "$INITRD"
  find . -print0 | sort -z | cpio --null -o -H newc --owner=0:0
) | gzip -9 > "$tmp_output"
gzip -t "$tmp_output"
mv -f "$tmp_output" "$OUTPUT"
cp "$WORK/early-module-vermagic.tsv" "$OUTPUT.module-vermagic.tsv"
sha256sum "$OUTPUT" "$OUTPUT.module-vermagic.tsv" > "$OUTPUT.SHA256SUMS"

{
  echo "halium_initramfs=$OUTPUT"
  echo "kernel_release=$KERNEL_RELEASE"
  echo "kernel_kmi=$KERNEL_KMI"
  echo "early_module_release=$MODULES_VERSION"
  echo "early_module_kmi=$MODULES_KMI"
  echo "early_module_count=$module_count"
  echo "modules_load_entries=$(wc -l < "$DEST/modules.load")"
  echo "ufs_core_module=$UFS_CORE_MODULE"
  echo "fips140=present"
  echo "ufs_pixel_fips140=present"
  echo "modules_dep=$DEST/modules.dep"
  echo "result=PASS"
} | tee /dev/stderr
 "$DEST/modules.load" || {
  echo "The FIPS core module is not listed in modules.load." >&2
  exit 1
}
grep -Eq '^ufs_pixel_fips140

# Verify modprobe resolves every requested early module with the final paths.
while IFS= read -r module; do
  [[ -z "$module" || "$module" == "#"* ]] && continue
  modprobe -d "$INITRD" -S "$KERNEL_RELEASE" -n "$module" >/dev/null || {
    echo "modprobe cannot resolve early module: $module" >&2
    exit 1
  }
done < "$DEST/modules.load"

find "$DEST" -type f -name 'modules.dep' -print -quit | grep -q . || {
  echo "depmod did not create modules.dep in the flattened module tree." >&2
  exit 1
}

tmp_output="$OUTPUT.tmp"
(
  cd "$INITRD"
  find . -print0 | sort -z | cpio --null -o -H newc --owner=0:0
) | gzip -9 > "$tmp_output"
gzip -t "$tmp_output"
mv -f "$tmp_output" "$OUTPUT"
cp "$WORK/early-module-vermagic.tsv" "$OUTPUT.module-vermagic.tsv"
sha256sum "$OUTPUT" "$OUTPUT.module-vermagic.tsv" > "$OUTPUT.SHA256SUMS"

{
  echo "halium_initramfs=$OUTPUT"
  echo "kernel_release=$KERNEL_RELEASE"
  echo "kernel_kmi=$KERNEL_KMI"
  echo "early_module_release=$MODULES_VERSION"
  echo "early_module_kmi=$MODULES_KMI"
  echo "early_module_count=$module_count"
  echo "modules_load_entries=$(wc -l < "$DEST/modules.load")"
  echo "ufs_core=present"
  echo "ufs_pixel_fips140=present"
  echo "modules_dep=$DEST/modules.dep"
  echo "result=PASS"
} | tee /dev/stderr
 "$DEST/modules.load" || {
  echo "The Pixel UFS FIPS driver is not listed in modules.load." >&2
  exit 1
}

# Verify modprobe resolves every requested early module with the final paths.
while IFS= read -r module; do
  [[ -z "$module" || "$module" == "#"* ]] && continue
  modprobe -d "$INITRD" -S "$KERNEL_RELEASE" -n "$module" >/dev/null || {
    echo "modprobe cannot resolve early module: $module" >&2
    exit 1
  }
done < "$DEST/modules.load"

find "$DEST" -type f -name 'modules.dep' -print -quit | grep -q . || {
  echo "depmod did not create modules.dep in the flattened module tree." >&2
  exit 1
}

tmp_output="$OUTPUT.tmp"
(
  cd "$INITRD"
  find . -print0 | sort -z | cpio --null -o -H newc --owner=0:0
) | gzip -9 > "$tmp_output"
gzip -t "$tmp_output"
mv -f "$tmp_output" "$OUTPUT"
cp "$WORK/early-module-vermagic.tsv" "$OUTPUT.module-vermagic.tsv"
sha256sum "$OUTPUT" "$OUTPUT.module-vermagic.tsv" > "$OUTPUT.SHA256SUMS"

{
  echo "halium_initramfs=$OUTPUT"
  echo "kernel_release=$KERNEL_RELEASE"
  echo "kernel_kmi=$KERNEL_KMI"
  echo "early_module_release=$MODULES_VERSION"
  echo "early_module_kmi=$MODULES_KMI"
  echo "early_module_count=$module_count"
  echo "modules_load_entries=$(wc -l < "$DEST/modules.load")"
  echo "ufs_core=present"
  echo "ufs_pixel_fips140=present"
  echo "modules_dep=$DEST/modules.dep"
  echo "result=PASS"
} | tee /dev/stderr
