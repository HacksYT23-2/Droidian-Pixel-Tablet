#!/usr/bin/env bash
set -euo pipefail

PORT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_TREE="${TANGORPRO_KERNEL_DIR:-}"

if [[ -z "$KERNEL_TREE" ]]; then
  echo "Set TANGORPRO_KERNEL_DIR to the synced Google TangorPro kernel manifest checkout" >&2
  exit 2
fi

BUILD_SCRIPT="$KERNEL_TREE/build_tangorpro.sh"
if [[ ! -x "$BUILD_SCRIPT" ]]; then
  echo "Missing executable: $BUILD_SCRIPT" >&2
  echo "Expected the android-gs-tangorpro-5.10-android13-qpr3 manifest linkfile." >&2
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
exec ./build_tangorpro.sh "$@"
