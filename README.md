# Droidian on Google Pixel Tablet (TangorPro)

Experimental Halium 13 / Droidian Phosh port for Google's Pixel Tablet
(`tangorpro`, Tensor G2 / GS201, arm64).

## Primary target: Android 16 CP1A

- Development branch: `ownership/tangorpro-full-port`
- Verified reference factory build: `CP1A.260505.005`, Android 16.0.0
- Official factory ZIP: `tangorpro-cp1a.260505.005-factory-75e3f7d4.zip`
- Verified factory SHA-256: `75e3f7d4bbe3a5e2648ee1f79c0f5d4231021cf0a1bda142724536d1d4713660`
- Stock kernel release: `6.1.145-android14-11-gfa1d6308d1fe-ab14691759`
- Google TangorPro kernel manifest branch: `android-gs-tangorpro-6.1-android16`
- Android Common Kernel GKI tag: `android14-6.1.145_r00`
- Userspace plan: Droidian Phosh, Halium initramfs and Android API 33 GSI

The CP1A factory package and checksum were downloaded from Google's official AOSP host and verified in CI. This is a reference baseline, not proof that the physical tablet currently runs CP1A. The repo also retains a CP4A Android 17 / 6.1.172 pipeline as a secondary target. Do not mix CP1A and CP4A kernel modules, boot images, factory blobs or AVB metadata.

## Run the Android 16 build

Open [GitHub Actions](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions) and run **Build TangorPro Android 16 CP1A port components** on `ownership/tangorpro-full-port`.

The parent run orchestrates the following reusable workflows under one Actions run ID:

1. CP1A.260505.005 factory audit, boot chain and stock module inspection.
2. TangorPro 6.1.145 device-tree / Android Common Kernel build.
3. Generic Halium ARM64 initramfs.
4. Generic Droidian Phosh / API 33 rootfs.
5. Generated Droidian TangorPro adaptation-package skeleton.
6. Built-vs-stock module vermagic and selected symbol-CRC comparison.
7. Phosh rootfs and embedded GSI validation.
8. Generic recovery installer inspection.
9. Sparse ext4 userdata container generation.
10. CP1A early UFS/FIPS module integration into the Halium initramfs.

A green workflow means only that its individual CI gates passed. Downloadable outputs are separate artifacts; they are not automatically a coherent set of flashable Android partitions.

## Port status

**There is not yet a complete bootable or flashable TangorPro Droidian image.**

The adaptation package is still a generated skeleton. The kernel and boot-critical modules must compile, pass CP1A stock compatibility checks and be integrated into a correctly built initramfs. Device-specific init/fstab/udev/firmware/service setup remains to be implemented from the audited factory data. A boot-chain packager still needs to validate Android header versions, exact partition capacities, AVB/vbmeta and rollback behavior.

No physical boot test has been performed. The following features therefore remain **Untested** under Droidian on the tablet:

- Display and GPU
- Touch
- Wi-Fi and Bluetooth
- Audio
- Charging and power management
- Sensors
- Cameras
- USB
- Suspend/resume
- Dock

A kernel module appearing in a stock image or a successful kernel build does not demonstrate that its feature works under Droidian.

## Flash safety

No flash, erase, userdata-format or slot-change command has been run. Do not flash any artifact from this repository as a finished ROM.

Before any future flash plan, the exact installed Android build, active slot and fastboot/fastbootd availability must be confirmed on the tablet. Every changed partition must be matched against the same official factory package, backed up off-device, and have tested stock restoration instructions. The exact AVB/vbmeta chain and target partition capacities must be verified first. Nothing in this README is a flashing guide.

## Repository map

- `.github/workflows/`: factory audits, kernel builds, initramfs, rootfs, ABI checks, validation and orchestration
- `scripts/`: Google kernel sync/build and early Halium module integration
- `configs/`: kernel config fragments and stock configuration snapshots
- `droidian/`: Droidian/Halium device config
- `Readme's/`: device baseline, kernel audit and porting research
- `NOTES.md`: detailed historical research and technical findings
- `STATUS.md`: latest evidence, CI runs, feature matrix and remaining gates


## Android 16 vendor API and rootfs selection

CP1A's stock vendor properties report:

- `ro.product.first_api_level=33`
- `ro.board.api_level=202504`
- `ro.board.api_frozen=true`
- `ro.vendor.build.version.sdk=36`

Android 14 QPR3 and later deprecate `ro.vndk.version`. AOSP derives the vendor API level using the frozen board level and the converted first API level. Since first API 33 remains numeric 33 in AOSP's conversion, the calculated vendor API level is `min(202504, 33) = 33`. That makes the repo's API 33 Droidian rootfs the source-backed **candidate** for this frozen vendor interface, despite the Android 16 system build. The runtime `ro.vendor.api_level` should still be checked on the physical tablet before treating GSI compatibility as final. This does not establish that the generic Halium13 container will boot on this kernel.

References: [AOSP vendor API level rules](https://source.android.com/docs/core/architecture/api-flags), [AOSP API conversion implementation](https://android.googlesource.com/platform/system/core/+/android16-qpr2-release/libvendorsupport/version_props.cpp), [Droidian rootfs API selection guidance](https://github.com/droidian/porting-guide/discussions/31).

The stock display script reads `ro.boot.primary_panel_drv`, but the property value was not found in the extracted `init_boot` ramdisk. The stock script falls back to `panel-samsung-emul` when the property is empty. The actual runtime property and selected panel module remain unverified.
