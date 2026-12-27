# Google Pixel Tablet (TangorPro): audited CP1A baseline

**Primary engineering target:** Android 16 factory build `CP1A.260505.005`.

## Device and factory provenance

- Device codename: `tangorpro`
- Product: Google Pixel Tablet
- SoC: Tensor G2 / GS201
- Architecture: arm64
- Official factory ZIP: `tangorpro-cp1a.260505.005-factory-75e3f7d4.zip`
- Official Google download: https://dl.google.com/dl/android/aosp/tangorpro-cp1a.260505.005-factory-75e3f7d4.zip
- SHA-256: `75e3f7d4bbe3a5e2648ee1f79c0f5d4231021cf0a1bda142724536d1d4713660`
- Factory package SHA verified by CI run [49914481785](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/49914481785).
- CP1A is a reference baseline. The physical tablet's current fingerprint and active slot have not been read by this project.

## Android and vendor API properties

Extracted from CP1A vendor build properties:

| Property | Value |
|---|---|
| `ro.vendor.build.id` | `CP1A.260505.005` |
| `ro.vendor.build.version.release` | `16` |
| `ro.vendor.build.version.sdk` | `36` |
| `ro.product.first_api_level` | `33` |
| `ro.board.api_level` | `202504` |
| `ro.board.api_frozen` | `true` |

Android 14 QPR3 and later deprecate `ro.vndk.version`. AOSP's vendor API calculation keeps SDK levels below API 35 as their numeric vendor API. For this frozen device, the derived candidate is `min(202504, 33) = 33`. This supports API33 as the Droidian rootfs/GSI selection candidate even though the installed Android framework is SDK36. Confirm `getprop ro.vendor.api_level` on the actual tablet before making a final compatibility claim.

References:
- https://source.android.com/docs/core/architecture/api-flags
- https://android.googlesource.com/platform/system/core/+/android16-qpr2-release/libvendorsupport/version_props.cpp
- https://github.com/droidian/porting-guide/discussions/31

## Kernel baseline

- Google device source manifest branch: `android-gs-tangorpro-6.1-android16`
- Stock release: `6.1.145-android14-11-gfa1d6308d1fe-ab14691759`
- Android Common Kernel tag: `android14-6.1.145_r00`
- Pinned common-kernel commit: `266f523db5be6cf93b3a2c4f58251dfa65768e35`
- Expected build-module vermagic family: `6.1.145-android14-11`

A matching release family is only an initial compatibility gate. The project also compares selected module symbol CRCs. Neither proves physical boot.

## Stock partition image sizes

These are byte sizes observed in the official factory package, not GPT partition capacities.

| Image | Factory image bytes |
|---|---:|
| `boot.img` | 67,108,864 |
| `init_boot.img` | 8,388,608 |
| `vendor_boot.img` | 67,108,864 |
| `vendor_kernel_boot.img` | 67,108,864 |
| `dtbo.img` | 16,777,216 |
| `vendor_dlkm.img` | 54,554,624 |
| `system_dlkm.img` | 11,714,560 |
| `vbmeta.img` | 12,288 |
| `vbmeta_system.img` | 8,192 |
| `vbmeta_vendor.img` | 4,096 |

Do not use these file sizes as fastboot partition capacity limits. GPT capacities and AVB relationships still require a separate audit.

## Stock early storage modules

The CP1A `vendor_kernel_boot` early ramdisk is a flat `/lib/modules/` tree, not a `/lib/modules/<release>/` tree. Its early modules.load includes the stock module names:
- `fips140.ko`
- `ufs-exynos-gs.ko`
- `ufs-pixel-fips140.ko`

This is distinct from other Android/TangorPro builds that may name the UFS core module differently. Do not substitute `ufs-exynos-core.ko` for the CP1A name.

The vendor DLKM module inventory also contains the touch, Mali, Wi-Fi and dock/pogo drivers. Presence in a stock partition is not a test of the driver's availability in Halium or Droidian.

## Display panel selection

Stock `init.display.sh` reads `ro.boot.primary_panel_drv`. That property value was not found in the extracted `init_boot` ramdisk; the actual boot-time property remains unknown. The stock display script contains a fallback value of `panel-samsung-emul` when the property is empty. Do not treat the fallback as proof that this is the active physical panel.

## Feature status

All hardware rows below remain **Untested** under Droidian on the physical tablet.

| Feature | Status |
|---|---|
| Display | Untested |
| Touch | Untested |
| GPU | Untested |
| Wi-Fi | Untested |
| Bluetooth | Untested |
| Audio | Untested |
| Charging / power | Untested |
| Sensors | Untested |
| Cameras | Untested |
| USB | Untested |
| Suspend / resume | Untested |
| Dock / pogo | Untested |

No feature is marked Working or Broken without a Droidian runtime log or a physical-device test.