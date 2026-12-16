# TangorPro factory image baseline

## Requested factory package

- Device: Google Pixel Tablet, codename `tangorpro`
- SoC: Tensor G2 / GS201
- Architecture: arm64
- Factory package: `tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip`
- Official download: https://dl.google.com/dl/android/aosp/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip
- Google-published SHA-256: `09b4f2ca8cbfe6f82eb5f07b3d87b2f532829ea68ee877fdd7ca4364e7b07df2`
- Google's official factory image table identifies `CP3A.261005.002.A1` as Android 17.0.0 (October 2026), not Android 16.

The user reports the tablet currently runs Android 16. The CP3A package is therefore not assumed to match the currently installed firmware. Do not downgrade the device, and do not combine this factory package's vendor modules with the Android 13 / 5.10 kernel.

## Audit status

The GitHub Actions factory audit downloads the official ZIP and verifies its checksum before inspecting it. At the time of this note, the workflow is still running; actual partition names, image sizes, boot header versions and embedded kernel release have not yet been confirmed from the archive.

## Required inventory

Record from the verified inner factory archive:
- `boot.img`
- `init_boot.img`
- `vendor_boot.img`
- `vendor_kernel_boot.img` if present
- `dtbo.img`
- `vbmeta.img`, `vbmeta_system.img`, `vbmeta_vendor.img`
- `super.img` and/or separate dynamic partition images
- `vendor_dlkm` and `system_dlkm` images or their contents inside `super.img)
- boot/vendor_boot header versions, page size, kernel/ramdisk sizes
- embedded kernel release and module vermagic
- partition sizes, AVB metadata and flashing metadata

No partition writes are authorized by this document.

## Historical Android 13 baseline

An earlier repository audit referenced a separate Android 13 factory package and Linux 5.10.198. Those old findings are historical only. The exact Android 13 kernel source branch selected for this port is:
`android-gs-tangorpro-5.10-android13-qpr3`.

Do not reuse historical image hashes, module lists, partition sizes or header values as if they describe CP3A.261005.002.A1.
