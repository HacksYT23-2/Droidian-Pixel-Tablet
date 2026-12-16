# TangorPro factory image baseline

## Current target status

The active target is the user's Android 16 Pixel Tablet installation and the factory package named `tangorpro-cp3a.261005.002.a1-factory-09b4f2ca`. The local factory directory supplied by the user is not accessible from this GitHub repository session. The image files have not been inspected in this session. Do not treat the older baseline below as describing the current device.

**Release naming discrepancy:** public factory catalog data currently associates `CP3A.261005.002.A1` with Android 17, while the user reports Android 16. Verify from the actual device and package before selecting vendor artifacts. Record `ro.build.version.release`, `ro.build.id`, and the kernel release extracted from `boot.img`.

## Historical baseline only: earlier Android 13 package

The following findings were recorded from a different factory package on 2026-10-07. They are retained for historical reference, not as assumptions about the current package.

- Device codename: `tangorpro`; SoC family: Google Tensor GS201.
- Kernel: Linux `5.10.198-android13-4-00050-g12f3388846c3-ab11920634`.
- Split boot layout included `boot`, `init_boot`, `vendor_boot`, `vendor_kernel_boot`, and `dtbo`.
- The old package used Android boot header v4 and separate vendor ramdisk/DTB components.

Do not mix this historical Android 13 / 5.10 kernel or its vendor artifacts with the current Android 16/17 installation.

## Current required inspection

Once the user's actual factory images are available, inspect and record build ID and Android release; boot image header/version and kernel release; `boot`, `init_boot`, `vendor_boot`, `vendor_kernel_boot`, `dtbo`, `vbmeta*`, `vendor_dlkm`, `system_dlkm`; DTB/DTBO contents and board compatibles; vendor ramdisk contents and module lists; exact partition sizes and active slot behavior.

No partition writes are authorized by this note.
