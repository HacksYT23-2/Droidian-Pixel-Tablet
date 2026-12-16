#!/bin/sh
set -eu

PORT_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
KERNEL_TREE=${TANGORPRO_KERNEL_DIR:-}

if [ -z "$KERNEL_TREE" ]; then
  echo "Set TANGORPRO_KERNEL_DIR to the synced TangorPro kernel device tree" >&2
  exit 2
fi

export TANGORPRO_PORT_ROOT="$PORT_ROOT"
export BUILD_AOSP_KERNEL=${BUILD_AOSP_KERNEL:-0}
if [ "$BUILD_AOSP_KERNEL" = "1" ]; then
  # The build-config script lives in configs/, while its Kconfig fragment
  # lives in droidian/. Keep these paths explicit and consistent.
  export GKI_DEFCONFIG_FRAGMENT="$PORT_ROOT/configs/tangorpro-gki-build.config"
else
  unset GKI_DEFCONFIG_FRAGMENT
fi

GOOGLE_HOST_TOOLS="$KERNEL_TREE/prebuilts/kernel-build-tools/linux-x86"
export HOSTCFLAGS=${HOSTCFLAGS:-"-I$GOOGLE_HOST_TOOLS/include"}
export HOSTLDFLAGS=${HOSTLDFLAGS:-"-fuse-ld=lld --sysroot=/ -L$GOOGLE_HOST_TOOLS/lib64 -Wl,-rpath,$GOOGLE_HOST_TOOLS/lib64"}

if [ ! -x "$KERNEL_TREE/build_tangorpro.sh" ]; then
  echo "Missing executable: $KERNEL_TREE/build_tangorpro.sh" >&2
  exit 3
fi

cd "$KERNEL_TREE"
exec ./build_tangorpro.sh "$@" "HOSTCFLAGS=$HOSTCFLAGS" "HOSTLDFLAGS=$HOSTLDFLAGS"
