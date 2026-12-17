#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  echo "Usage: $0 HALIUM_INITRAMFS.gz EARLY_VENDOR_RAMDISK.lz4 MODULES_LOAD KERNEL_RELEASE OUTPUT.gz" >&2
  exit 2
}
[[ $# -eq 5 ]] || usage

HALIUM_INITRAMFS="$1"
EARLY_VENDOR_RAMDISK="$2"
MODULES_LOAD="$3"
KERNEL_RELEASE="$4"
OUTPUT="$5"

for tool in gzip lz4 cpio depmod modprobe find sort; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Required tool is missing: $tool" >&2
    exit 2
  }
done
for file in "$HALIUM_INITRAMFS" "$EARLY_VENDOR_RAMDISK" "$MODULES_LOAD"; do
  [[ -s "$file" ]] || {
    echo "Required input is missing or empty: $file" >&2
    exit 2
  }
done

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
INITRD="$WORK/initrd"
EARLY="$WORK/early"
mkdir -p "$INITRD" "$EARLY" "$(dirname "$OUTPUT")"

gzip -t "$HALIUM_INITRAMFS"
gzip -dc "$HALIUM_INITRAMFS" | (
  cd "$INITRD"
  cpio -idm --quiet --no-absolute-filenames
)

lz4 -d -q -f "$EARLY_VENDOR_RAMDISK" "$WORK/early.cpio"
cpio -t < "$WORK/early.cpio" >/dev/null
(
  cd "$EARLY"
  cpio -idm --quiet --no-absolute-filenames < "$WORK/early.cpio"
)

MODULES_BASE="$EARLY/lib/modules"
[[ -d "$MODULES_BASE" ]] || {
  echo "Early vendor ramdisk has no /lib/modules tree." >&2
  exit 1
}

MODULES_VERSION_DIR=""
while IFS= read -r candidate; do
  [[ -d "$candidate" ]] || continue
  MODULES_VERSION_DIR="$candidate"
  break
done < <(find "$MODULES_BASE" -mindepth 1 -maxdepth 1 -type d -print | sort)

[[ -n "$MODULES_VERSION_DIR" ]] || {
  echo "No versioned module directory was found under $MODULES_BASE." >&2
  find "$EARLY" -maxdepth 6 -type d -path '*/lib/modules*' -print >&2
  exit 1
}
MODULES_VERSION="$(basename "$MODULES_VERSION_DIR")"

module_count="$(find "$MODULES_VERSION_DIR" -type f -name '*.ko' | wc -l)"
[[ "$module_count" -gt 0 ]] || {
  echo "The early vendor ramdisk module directory contains no .ko files." >&2
  exit 1
}

# Validate every module path listed by the Google build before copying it.
while IFS= read -r entry || [[ -n "$entry" ]]; do
  entry="${entry%%
  [[ -z "$entry" || "$entry" == \#* ]] && continue
  entry="${entry#./}"
  [[ -f "$MODULES_VERSION_DIR/$entry" ]] || {
    echo "modules.load entry is absent from the early vendor ramdisk: $entry" >&2
    exit 1
  }
done < "$MODULES_LOAD"

DEST="$INITRD/lib/modules"
mkdir -p "$DEST/$MODULES_VERSION"
cp -a "$MODULES_VERSION_DIR/." "$DEST/$MODULES_VERSION/"

# Generate dependency metadata while modules are still in their normal
# versioned directory. Halium later creates /lib/modules/$(uname -r) as a
# symlink to /lib/modules, so the generated metadata is flattened alongside
# the module tree below.
depmod -a -b "$INITRD" "$MODULES_VERSION"

# Move the version directory contents to /lib/modules itself. This matches
# the layout expected by scripts/halium::load_kernel_modules().
shopt -s dotglob nullglob
for item in "$DEST/$MODULES_VERSION"/*; do
  mv -f "$item" "$DEST/"
done
rmdir "$DEST/$MODULES_VERSION"

# Convert kernel/.../module.ko paths to module names for modprobe.
awk '
  {
    sub(/\r$/, "")
    if ($0 == "" || $0 ~ /^[[:space:]]*#/) next
    name = $1
    sub(/^.*\//, "", name)
    sub(/\.ko([.].*)?$/, "", name)
    gsub(/-/, "_", name)
    print name
  }
' "$MODULES_LOAD" > "$DEST/modules.load"
[[ -s "$DEST/modules.load" ]] || {
  echo "The generated top-level /lib/modules/modules.load is empty." >&2
  exit 1
}

# The running kernel release may have a different SCM suffix from the GKI
# vendor-module release. Expose the flattened module root under uname -r.
ln -sfn . "$DEST/$KERNEL_RELEASE"

# Verify that modprobe can resolve every requested early module using the
# exact lookup path and release string used by the initramfs.
while IFS= read -r module || [[ -n "$module" ]]; do
  [[ -z "$module" || "$module" == \#* ]] && continue
  modprobe -d "$INITRD" -S "$KERNEL_RELEASE" -n "$module" >/dev/null || {
    echo "modprobe cannot resolve early module: $module" >&2
    exit 1
  }
done < "$DEST/modules.load"

grep -Eq '^ufs_exynos_core$' "$DEST/modules.load" || {
  echo "The UFS core driver is not listed in the top-level modules.load." >&2
  exit 1
}
find "$DEST" -type f -name 'ufs-exynos-core.ko' -print -quit | grep -q . || {
  echo "The UFS core driver is absent from the rebuilt Halium initramfs." >&2
  exit 1
}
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

{
  echo "halium_initramfs=$OUTPUT"
  echo "kernel_release=$KERNEL_RELEASE"
  echo "early_module_release=$MODULES_VERSION"
  echo "early_module_count=$module_count"
  echo "modules_load_entries=$(wc -l < "$DEST/modules.load")"
  echo "ufs_driver=$(find "$DEST" -type f -name 'ufs-exynos-core.ko' -print -quit)"
  echo "modules_dep=$DEST/modules.dep"
  echo "result=PASS"
} | tee /dev/stderr
\r'}"
  [[ -z "$entry" || "$entry" == \#* ]] && continue
  entry="${entry#./}"
  [[ -f "$MODULES_VERSION_DIR/$entry" ]] || {
    echo "modules.load entry is absent from the early vendor ramdisk: $entry" >&2
    exit 1
  }
done < "$MODULES_LOAD"

DEST="$INITRD/lib/modules"
mkdir -p "$DEST/$MODULES_VERSION"
cp -a "$MODULES_VERSION_DIR/." "$DEST/$MODULES_VERSION/"

# Generate dependency metadata while modules are still in their normal
# versioned directory. Halium later creates /lib/modules/$(uname -r) as a
# symlink to /lib/modules, so the generated metadata is flattened alongside
# the module tree below.
depmod -a -b "$INITRD" "$MODULES_VERSION"

# Move the version directory contents to /lib/modules itself. This matches
# the layout expected by scripts/halium::load_kernel_modules().
shopt -s dotglob nullglob
for item in "$DEST/$MODULES_VERSION"/*; do
  mv -f "$item" "$DEST/"
done
rmdir "$DEST/$MODULES_VERSION"

# Convert kernel/.../module.ko paths to module names for modprobe.
awk '
  {
    sub(/\\r$/, "")
    if ($0 == "" || $0 ~ /^[[:space:]]*#/) next
    name = $1
    sub(/^.*\\//, "", name)
    sub(/\\.ko([.].*)?$/, "", name)
    gsub(/-/, "_", name)
    print name
  }
' "$MODULES_LOAD" > "$DEST/modules.load"
[[ -s "$DEST/modules.load" ]] || {
  echo "The generated top-level /lib/modules/modules.load is empty." >&2
  exit 1
}

# The running kernel release may have a different SCM suffix from the GKI
# vendor-module release. Expose the flattened module root under uname -r.
ln -sfn . "$DEST/$KERNEL_RELEASE"

# Verify that modprobe can resolve every requested early module using the
# exact lookup path and release string used by the initramfs.
while IFS= read -r module || [[ -n "$module" ]]; do
  [[ -z "$module" || "$module" == \#* ]] && continue
  modprobe -d "$INITRD" -S "$KERNEL_RELEASE" -n "$module" >/dev/null || {
    echo "modprobe cannot resolve early module: $module" >&2
    exit 1
  }
done < "$DEST/modules.load"

grep -Eq '^ufs_exynos_core$' "$DEST/modules.load" || {
  echo "The UFS core driver is not listed in the top-level modules.load." >&2
  exit 1
}
find "$DEST" -type f -name 'ufs-exynos-core.ko' -print -quit | grep -q . || {
  echo "The UFS core driver is absent from the rebuilt Halium initramfs." >&2
  exit 1
}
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

{
  echo "halium_initramfs=$OUTPUT"
  echo "kernel_release=$KERNEL_RELEASE"
  echo "early_module_release=$MODULES_VERSION"
  echo "early_module_count=$module_count"
  echo "modules_load_entries=$(wc -l < "$DEST/modules.load")"
  echo "ufs_driver=$(find "$DEST" -type f -name 'ufs-exynos-core.ko' -print -quit)"
  echo "modules_dep=$DEST/modules.dep"
  echo "result=PASS"
} | tee /dev/stderr
