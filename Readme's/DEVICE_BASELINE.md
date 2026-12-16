# TangorPro factory image baseline

## Requested factory package

- Device: Google Pixel Tablet, codename `tangorpro`
- SoC: Tensor G2 / GS201
- Architecture: arm64
- Factory package: `tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip`
- Official download: https://dl.google.com/dl/android/aosp/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip
- Google-published SHA-256: `09b4f2ca8cbfe6f82eb5f07b3d87b2f532829ea68ee877fdd7ca4364e7b07df2`
- Verified downloaded archive size: 3,832,276,946 bytes.
- Google identifies `CP3A.261005.002.A1` as Android 17.0.0, not Android 16.

The user reports Android 16 currently installed. The CP3A package is therefore not assumed to match the installed firmware. Do not downgrade the device or mix this factory package's 6.1 modules with Android 13 / 5.10 kernel artifacts.

## Verified boot-chain facts from CP3A

- Kernel release embedded in `boot.img`: `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`.
- `boot.img`: 67,108,864 bytes; Android boot header v4; kernel 16,637,222 bytes; ramdisk size 0.
- `init_boot.img`: 8,388,608 bytes; Android boot header v4; ramdisk 2,714,535 bytes.
- `vendor_boot.img`: 67,108,864 bytes; vendor boot header v4; page size 2048; vendor ramdisk 21,086,222 bytes; bootconfig 77 bytes; DTB size 0.
- `vendor_kernel_boot.img`: 67,108,864 bytes; vendor boot header v4; page size 2048; vendor ramdisk 5,852,981 bytes; embedded DTB 886,583 bytes; bootconfig size 0.
- `dtbo.img`: 16,777,216 bytes.
- `vbmeta.img`: 12,288 bytes.
- `vbmeta_system.img`: 8,192 bytes.
- `vbmeta_vendor.img`: 4,096 bytes.
- `vendor_dlkm.img`: 54,669,312 bytes, ext filesystem image.
- `system_dlkm.img`: 11,726,848 bytes, ext filesystem image.

## Verified stock module audit

- `vendor_dlkm`: 319 kernel modules.
  - 59 modules: `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`
  - 259 modules: `6.1.162-android14-11-gd7a0a08e0e15-ab16261946`
  - 1 module: `6.1.75-android14-11-g5dc2bc296647-ab11690398`
- `system_dlkm`: 59 modules, all with vermagic `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`.
- No stock DLKM module has a 5.10 vermagic.
- Relevant vendor module names include `synadhd.ko`, `goog_touch_interface.ko`, `nvt_touch.ko`, `gs-panel.ko`, `gs-drm-connector.ko`, and `mali_kbase.ko`.

This is strong evidence that the CP3A stock kernel and modules are 6.1-based. A 5.10 kernel cannot load these 6.1 modules; do not place them in a 5.10 DLKM image.

The package's `android-info.txt` requires:
- board `tangorpro`
- partition `vendor_kernel_boot`
- bootloader version `tangorpro-17.0-15902555`

Its `fastboot-info.txt` sequence lists boot, init_boot, dtbo, vendor_kernel_boot, pvmfw, vendor_boot, vbmeta, vbmeta_system, vbmeta_vendor, then fastbootd logical partitions system, system_dlkm, system_ext, product, vendor, vendor_dlkm and system_other on the other slot.

The inner factory archive contains separate system, product, vendor, system_ext and system_other images plus a small `super_empty.img`; it does not contain a monolithic `super.img`.

## Audit status

The official factory ZIP checksum, split boot headers, kernel release, partition image sizes, DLKM filesystems, module paths and module vermagic were verified by GitHub Actions. Artifacts are available in the factory audit workflow; no binaries are committed to git.

## Historical Android 13 baseline

An earlier repository audit referenced a separate Android 13 factory package and Linux 5.10.198. Those old findings are historical only. The exact Android 13 kernel source branch selected for this port is:
`android-gs-tangorpro-5.10-android13-qpr3`.

Do not reuse historical image hashes, module lists, partition sizes or header values as if they describe CP3A.261005.002.A1.

No partition writes are authorized by this document.
