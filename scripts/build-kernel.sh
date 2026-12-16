#!/bin/sh
set -eu

PORT_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
KERNEL_TREE=${TANGORPRO_KERNEL_DIR:-}

if [ -z "$KERNEL_TREE" ]; then
  echo "Set TANGORPRO_KERNEL_DIR to the root of the synced Google kernel manifest checkout" >&2
  exit 2
fi

DEVICE_BUILD_SCRIPT="$KERNEL_TREE/private/devices/google/tangorpro/build_tangorpro.sh"
if [ ! -x "$DEVICE_BUILD_SCRIPT" ]; then
  echo "Missing executable: $DEVICE_BUILD_SCRIPT" >&2
  exit 3
fi

export TANGORPRO_PORT_ROOT="$PORT_ROOT"
export BUILD_AOSP_KERNEL=${BUILD_AOSP_KERNEL:-0}
if [ "$BUILD_AOSP_KERNEL" = "1" ]; then
  export GKI_DEFCONFIG_FRAGMENT="$PORT_ROOT/configs/tangorpro-gki-build.config"
else
  unset GKI_DEFCONFIG_FRAGMENT
fi

GOOGLE_HOST_TOOLS="$KERNEL_TREE/prebuilts/kernel-build-tools/linux-x86"
export HOSTCFLAGS=${HOSTCFLAGS:-"-I$GOOGLE_HOST_TOOLS/include"}
export HOSTLDFLAGS=${HOSTLDFLAGS:-"-fuse-ld=lld --sysroot=/ -L$GOOGLE_HOST_TOOLS/lib64 -Wl,-rpath,$GOOGLE_HOST_TOOLS/lib64"}

# The device build script invokes private/gs-google/build_slider.sh using
# paths relative to the manifest checkout root. Keep that as the working dir.
cd "$KERNEL_TREE"
exec "$DEVICE_BUILD_SCRIPT" "$@" "HOSTCFLAGS=$HOSTCFLAGS" "HOSTLDFLAGS=$HOSTLDFLAGS"
