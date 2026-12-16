#!/usr/bin/env bash
set -euo pipefail

PORT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_TREE="${TANGORPRO_KERNEL_DIR:-}"

if [[ -z "$KERNEL_TREE" ]]; then
  echo "Set TANGORPRO_KERNEL_DIR to the root of the synced Google kernel manifest checkout" >&2
  exit 2
fi

# repo manifest creates this top-level linkfile for the device-specific build.
BUILD_SCRIPT="$KERNEL_TREE/build_tangorpro.sh"
if [[ ! -x "$BUILD_SCRIPT" ]]; then
  echo "Missing executable: $BUILD_SCRIPT" >&2
  exit 3
fi

export TANGORPRO_PORT_ROOT="$PORT_ROOT"
export BUILD_AOSP_KERNEL="${BUILD_AOSP_KERNEL:-1}"
export SKIP_MRPROPER="${SKIP_MRPROPER:-1}"
export FAST_BUILD="${FAST_BUILD:-1}"

if [[ "$BUILD_AOSP_KERNEL" == "1" ]]; then
  export GKI_DEFCONFIG_FRAGMENT="$PORT_ROOT/configs/tangorpro-gki-build.config"
else
  unset GKI_DEFCONFIG_FRAGMENT || true
fi

GOOGLE_HOST_TOOLS="$KERNEL_TREE/prebuilts/kernel-build-tools/linux-x86"
export HOSTCFLAGS="${HOSTCFLAGS:--I$GOOGLE_HOST_TOOLS/include}"
export HOSTLDFLAGS="${HOSTLDFLAGS:--fuse-ld=lld --sysroot=/ -L$GOOGLE_HOST_TOOLS/lib64 -Wl,-rpath,$GOOGLE_HOST_TOOLS/lib64}"

cd "$KERNEL_TREE"
exec ./build_tangorpro.sh "$@"
