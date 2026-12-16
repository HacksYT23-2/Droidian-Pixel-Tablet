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
  echo "Check that repo sync completed for android-gs-tangorpro-6.1-android16." >&2
  exit 3
fi

export TANGORPRO_PORT_ROOT="$PORT_ROOT"
export BUILD_AOSP_KERNEL="${BUILD_AOSP_KERNEL:-1}"
export GKI_DEFCONFIG_FRAGMENT="$PORT_ROOT/configs/tangorpro-gki-build.config"

cd "$KERNEL_TREE"
exec ./build_tangorpro.sh "$@"
