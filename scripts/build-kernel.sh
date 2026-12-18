#!/usr/bin/env bash
set -Eeuo pipefail

PORT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_TREE="${TANGORPRO_KERNEL_DIR:-$PORT_ROOT/kernel}"
# TangorPro's current Android 16 kernel line. Override explicitly only for
# historical branches; do not silently default new builds to Android 13/5.10.
KERNEL_BRANCH="${TANGORPRO_KERNEL_BRANCH:-android-gs-tangorpro-6.1-android16}"
ACTION="${1:---build-only}"

case "$ACTION" in
  --sync-only|--build-only|--sync-and-build) ;;
  *)
    echo "Usage: $0 [--sync-only|--build-only|--sync-and-build]" >&2
    exit 2
    ;;
esac
if [[ $# -gt 1 ]]; then
  echo "Unexpected extra arguments: $*" >&2
  exit 2
fi

mkdir -p "$KERNEL_TREE"

sync_sources() {
  command -v repo >/dev/null 2>&1 || {
    echo "The Android repo launcher is missing from PATH." >&2
    exit 2
  }

  echo "Initializing Google kernel manifest: $KERNEL_BRANCH"
  cd "$KERNEL_TREE"
  repo init \
    -u https://android.googlesource.com/kernel/manifest \
    -b "$KERNEL_BRANCH" \
    --depth=1
  repo sync \
    -c \
    -j"${REPO_JOBS:-2}" \
    --no-clone-bundle \
    --no-tags \
    --force-sync
  repo manifest -r > "$PORT_ROOT/build-kernel-manifest-pinned.xml"
  grep -q "$KERNEL_BRANCH" "$PORT_ROOT/build-kernel-manifest-pinned.xml" || {
    echo "ERROR: pinned manifest does not contain expected branch $KERNEL_BRANCH" >&2
    exit 4
  }
  echo "Pinned manifest saved: $PORT_ROOT/build-kernel-manifest-pinned.xml"
}

if [[ "$ACTION" == "--sync-only" || "$ACTION" == "--sync-and-build" ]]; then
  sync_sources
  if [[ "$ACTION" == "--sync-only" ]]; then
    echo "Kernel manifest synchronization completed."
    exit 0
  fi
fi

BUILD_SCRIPT="$KERNEL_TREE/build_tangorpro.sh"
if [[ ! -x "$BUILD_SCRIPT" ]]; then
  # The device project is the canonical source of the build entry point.
  BUILD_SCRIPT="$KERNEL_TREE/private/devices/google/tangorpro/build_tangorpro.sh"
fi
if [[ ! -x "$BUILD_SCRIPT" ]]; then
  echo "Missing TangorPro build entry point in the synchronized manifest." >&2
  echo "Expected build_tangorpro.sh at the manifest root or under private/devices/google/tangorpro/." >&2
  echo "Kernel tree: $KERNEL_TREE" >&2
  find "$KERNEL_TREE" -maxdepth 5 -type f -name 'build_tangorpro.sh' -print >&2 || true
  exit 3
fi

export TANGORPRO_PORT_ROOT="$PORT_ROOT"
export BUILD_AOSP_KERNEL="${BUILD_AOSP_KERNEL:-1}"
export SKIP_MRPROPER="${SKIP_MRPROPER:-1}"
export FAST_BUILD="${FAST_BUILD:-1}"
export GKI_DEFCONFIG_FRAGMENT="$PORT_ROOT/configs/tangorpro-gki-build.config"

GOOGLE_HOST_TOOLS="$KERNEL_TREE/prebuilts/kernel-build-tools/linux-x86"
if [[ -d "$GOOGLE_HOST_TOOLS" ]]; then
  export HOSTCFLAGS="${HOSTCFLAGS:--I$GOOGLE_HOST_TOOLS/include}"
  export HOSTLDFLAGS="${HOSTLDFLAGS:--fuse-ld=lld --sysroot=/ -L$GOOGLE_HOST_TOOLS/lib64 -Wl,-rpath,$GOOGLE_HOST_TOOLS/lib64}"
fi

cd "$KERNEL_TREE"
echo "Building TangorPro from $KERNEL_BRANCH"
exec "$BUILD_SCRIPT"
