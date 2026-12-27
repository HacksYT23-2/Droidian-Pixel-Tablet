# Droidian on Google Pixel Tablet (TangorPro)

Experimental Halium 13 / Droidian Phosh port for the Google Pixel Tablet
(`tangorpro`, Tensor G2 / GS201, arm64).

## Active development

- Branch: `ownership/tangorpro-full-port`
- Current verified factory audit target: CP4A.261205.008.B2, Android 17.0.0
- Factory kernel release: 6.1.172 Android 14 GKI line
- Google TangorPro device source branch: `android-gs-tangorpro-6.1-android16`
- GKI core experiment: `android14-6.1.172_r00`
- Userspace plan: Droidian Phosh + Halium 13 / Android API 33 GSI

The CP4A factory image is a verified reference target in CI. It is **not assumed to match the Android build currently installed on any particular tablet**. Confirm the device build before considering a flash.

## Build workflow

The ownership branch is configured to run **Build TangorPro CP4A port components** after relevant source/workflow changes. It orchestrates:

1. CP4A factory image and module audit
2. TangorPro device-tree / Android Common Kernel build
3. Generic Halium initramfs build
4. Generic Droidian Phosh/API33 rootfs build
5. Official Droidian adaptation-package skeleton build
6. Stock module-vermagic comparison using exact child run IDs
7. Phosh rootfs/GSI validation and generic recovery-installer inspection
8. Sparse userdata-container build

Open the [GitHub Actions runs](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions) to inspect current jobs, logs and downloadable artifacts. Each output is only as trustworthy as its own successful validation report. Failed jobs must be diagnosed from their logs before source changes are considered complete.

## Current limitations

**This repository does not yet contain a bootable or flashable TangorPro Droidian image.**

The generic rootfs and generic Halium initramfs are separate inputs, not a fully integrated device image. The generated Droidian adaptation package is a skeleton, not working hardware configuration. The CP4A kernel job has not yet completed compilation on the ownership branch.

Before a device image can be assembled, the project still needs a matching kernel/module ABI, verified early storage-driver integration, real device init/fstab/udev/firmware and service configuration, exact boot-chain repacking, AVB/vbmeta and partition-capacity checks, and physical-device validation.

## Feature status

No feature has been demonstrated working under Droidian on the physical tablet. Current status is **Untested** for display, touch, GPU, Wi-Fi, Bluetooth, audio, charging, sensors, cameras, USB, suspend/resume and dock. Do not interpret stock Android driver presence or a successful kernel compile as evidence of a working Droidian feature.

## Safety

No flash, erase, userdata-format or slot-change command has been run. Do not flash artifacts from this repository as a finished ROM. Any future flash plan must identify the tablet's exact installed build and active slot, verify every partition and AVB detail against its matching official factory package, include off-device backups and tested stock restore files, and be reviewed before any device write.

## Repository layout

- `.github/workflows/`: factory audits, kernel, rootfs, initramfs, validation and orchestration
- `scripts/`: kernel build and initramfs integration helpers
- `configs/`: stock snapshots and kernel build/config fragments
- `droidian/`: Halium/Droidian kernel fragment
- `Readme's/`: device baseline, kernel audit and port plan
- `NOTES.md`: detailed historical research and build notes
- `STATUS.md`: current evidence-based status, feature matrix and next gates
