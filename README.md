# Droidian for Google Pixel Tablet (TangorPro)

An experimental Halium/Droidian Phosh port for the Google Pixel Tablet
(`tangorpro`, Tensor G2 / GS201, arm64).

## Current target

- Android 16 vendor baseline
- Google TangorPro 6.1 kernel source branch: `android-gs-tangorpro-6.1-android16`
- Droidian `next` Phosh rootfs recipe, API 33 device template
- First bring-up goals: USB networking/SSH, display, touch, and Wi-Fi

## Build with GitHub Actions

Open **Actions → Build everything (Android 16 kernel, initramfs, Phosh rootfs, adaptation, userdata) → Run workflow** and select branch `step1/kernel-android16`.

Optional inputs:
- `stock_build`: exact Android build from Settings → About tablet
- `factory_zip_url` and `factory_zip_sha256`: official factory ZIP and its verified SHA256, together
- `rootfs_size_gib`: inner ext4 rootfs size; defaults to 8 GiB

The orchestrator dispatches and waits for these workflows:
1. `tangorpro-kernel-android16.yml`: Android 16 / 6.1 kernel and module build, source manifest and hashes
2. `rootfs-build.yml`: generic Droidian Phosh rootfs
3. `halium-initramfs-build.yml`: generic Halium initramfs
4. `adaptation-template.yml`: generated and built Droidian device-package skeleton
5. `rootfs-fastboot-userdata.yml`: sparse ext4 userdata container holding the rootfs

Each component run uploads its own artifact and diagnostics. The top-level run links to every child run. If a component fails, inspect its run logs and diagnostic artifact before changing source or retrying.

## Important safety / maturity notice

**This repository is experimental and is not a verified flashable ROM.**

CI artifacts may be labelled **built** or **validated in CI** only when the relevant run and artifact exist. They are not **boot-tested on device** unless the physical tablet has actually booted them.

The generic initramfs, generic Phosh rootfs, and adaptation skeleton are not yet a complete device-specific port. Before flashing, the project still needs:
- exact installed Android factory build and partition layout confirmation
- 6.1 kernel/module compatibility audit against that exact stock image
- device-specific init/fstab/module loading and display/touch/Wi-Fi configuration
- image header, size, AVB/vbmeta and rollback validation
- exact backup and stock-recovery instructions
- physical boot testing and serial/USB logs

Do not flash generated candidates or wipe userdata based on this README. No workflow in this repository flashes a tablet.

## Repository map

- `.github/workflows/`: kernel, rootfs, initramfs, adaptation, audits, and orchestration workflows
- `scripts/build-kernel.sh`: sync/build helper for the Google kernel manifest
- `scripts/prepare-halium-initramfs.sh`: audit and stage early kernel modules for initramfs
- `configs/`: kernel build configuration fragments
- `droidian/`: Droidian device configuration and package inputs
- `NOTES.md`: accumulated research, build evidence, and unresolved porting details
