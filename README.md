# Droidian for Google Pixel Tablet (TangorPro)

An experimental Droidian/Phosh port for the Google Pixel Tablet (`tangorpro`, Tensor G2 / GS201, arm64).

**This repository does not currently contain a verified bootable or flashable TangorPro image.** Generic userspace components have been built by older CI runs, but no current 6.1.172 kernel build, device-matched boot-chain package, or physical tablet boot has been verified.

## Current development target

The latest published Pixel Tablet global build identified during this work is CP4A.261205.008.B2 (Android 17). Google's update notes for this build mention fixes affecting audio/Bluetooth, battery/charging, camera, display/graphics, touch, and Wi-Fi. The factory archive URL and checksum in the CP4A audit workflow are a candidate sourced from a third-party factory index; CI must independently download it and verify its SHA-256 before treating it as audited.

The kernel experiment uses:
- TangorPro device tree and Google module projects from `android-gs-tangorpro-6.1-android16`.
- Android Common Kernel tag `android14-6.1.172_r00`.
- Exact stock module ABI checks against the CP4A factory audit before a kernel artifact is considered compatible enough for further packaging.

This is deliberately an experiment. The Google TangorPro 6.1 device source branch is old, and its manifest's common kernel is 6.1.124. The build workflow pins the common kernel separately to 6.1.172. Whether the resulting vendor modules actually match the factory ABI is an open build gate, not an assumption.

## Current feature status

Display, touch, GPU acceleration, Wi-Fi, Bluetooth, audio, charging, sensors, cameras, USB, suspend/resume, and dock are all **Untested on Droidian on physical hardware**. There is no verified feature currently marked Working.

See [STATUS.md](STATUS.md) for build evidence, source findings, blockers and the complete feature table.

## Build workflows

Development branch: `bringup/tangorpro-android17-port`.

After this branch is merged into the repository's default branch, start **Actions → Build TangorPro CP4A port components → Run workflow**. It dispatches:

1. CP4A factory archive and partition/module audit.
2. TangorPro 6.1.172 kernel and Google module build.
3. Generic Halium ARM64 initramfs.
4. Generic Droidian Phosh rootfs.
5. Droidian TangorPro adaptation-package skeleton.
6. Exact full `vermagic` comparison for selected boot-critical modules.
7. Early UFS/FIPS module integration into the Halium initramfs, with Android KMI verification.
8. Sparse ext4 userdata container build.

Each child run uses the actual run ID from the same orchestration, uploads its own artifact, and retains diagnostics. A passing component build does not imply the entire port boots.

## Safety and maturity

- No workflow in this repository flashes, erases, formats, or changes a tablet slot.
- Do not use the historical Android 13 / Linux 5.10 candidate artifacts with Android 16/17 6.1 factory images.
- The old 5.10 candidate packager and release publisher are disabled on the development branch.
- There is not yet a final boot-chain image assembler. The device adaptation package is still a skeleton.
- No `FLASH.md` is provided for the new candidate until the exact installed build, partition sizes, AVB/vbmeta state, backup plan and stock recovery route are verified.
- Never flash an image merely because its kernel or rootfs workflow passed.

## Repository map

- `.github/workflows/`: factory audit, kernel build, generic userspace builds, ABI verification, initramfs integration and CI orchestration
- `scripts/build-kernel.sh`: sync/build helper for Google's TangorPro kernel manifest
- `scripts/prepare-halium-initramfs.sh`: merges matching early vendor modules into a generic Halium initramfs and rejects mismatched Android KMI
- `configs/`: kernel build configuration fragments
- `droidian/`: Droidian device configuration inputs
- `Readme's/`: port research and technical notes
- `STATUS.md`: authoritative project status and handoff record
