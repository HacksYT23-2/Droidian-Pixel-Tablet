# TangorPro CP1A kernel and early-module audit

## Primary target

- Factory: CP1A.260505.005 / Android 16
- Device manifest: `android-gs-tangorpro-6.1-android16`
- Android Common Kernel: `android14-6.1.145_r00`
- Pinned Common Kernel SHA: `266f523db5be6cf93b3a2c4f58251dfa65768e35`
- Stock kernel release: `6.1.145-android14-11-gfa1d6308d1fe-ab14691759`
- Build module vermagic must begin with `6.1.145-android14-11`.

The prior Android 13 / 5.10 target is historical and must not be used for CP1A. CP4A / 6.1.172 is a separate Android 17 target and its kernel modules must not be mixed with CP1A.

## Halium configuration integration

The TangorPro device package uses the shared GS201 Kleaf device configuration. The CP1A kernel workflow:
1. Syncs the Google TangorPro manifest.
2. Exports `droidian/tangorpro.fragment` from the TangorPro Bazel package.
3. Adds the fragment label to the GS201 `devices_defconfig_fragments` filegroup consumed by the actual `kernel_build` rule.
4. Inspects the generated device `.config`, not just the input fragment.
5. Gates the UFS/FIPS, Wi-Fi, touch, Mali and RNDIS modules in the final output.
6. Emits module vermagic and selected symbol CRC tables for comparison against CP1A stock modules.

A fragment appearing in the source tree is not enough. The generated final `.config` must prove the options are enabled.

## CP1A early vendor ramdisk facts

The official CP1A `vendor_kernel_boot.img` early vendor ramdisk was unpacked. It uses a flat directory:

```
/lib/modules/*.ko
/lib/modules/modules.load
```

The early load list contains these storage-critical modules:
- `fips140.ko`
- `ufs-exynos-gs.ko`
- `ufs-pixel-fips140.ko`

The kernel helper and CP1A workflows must use these exact names. Do not assume that the generic `ufs-exynos-core.ko` name applies to CP1A. Another source branch may have a different driver name, so the common initramfs helper accepts either `ufs-exynos-gs` or `ufs-exynos-core`, while the CP1A-specific build gates require `ufs-exynos-gs`.

The flat module tree also matters: the integration helper now supports both flat and versioned module layouts. For a flat tree, it derives the module-directory key from the built kernel release, then verifies each early module's Android KMI from its vermagic.

## Module groups to validate

| Area | CP1A stock names / evidence |
|---|---|
| Early storage / FIPS | `fips140.ko`, `ufs-exynos-gs.ko`, `ufs-pixel-fips140.ko` in vendor_kernel_boot ramdisk |
| Synaptics Wi-Fi | `synadhd.ko` |
| Novatek touch | `nvt_touch.ko` |
| Google touch interface | `goog_touch_interface.ko` |
| Mali GPU | `mali_kbase.ko`, `mali_pixel.ko` |
| Dock / pogo | `google_dock.ko`, `pogo_transport.ko` |

The Wi-Fi, touch, GPU and dock modules appear in stock vendor module inventory. Their presence does not prove that Android HALs, firmware, permissions or sysfs setup can run in Halium.

## Compatibility gates

1. Build the 6.1.145 kernel and all required modules.
2. Check the final release string.
3. Check every built module's vermagic prefix.
4. Compare selected stock-vs-built symbol CRC tables for UFS/FIPS, Wi-Fi, touch and Mali.
5. Integrate only the exact CP1A early modules into Halium initramfs.
6. Check module load ordering and `depmod` resolution in the resulting initramfs.

A passing vermagic family is not a full ABI proof. Symbol CRC matches are still only a selected-module compatibility check, not a boot test.

## Current state

- Factory CP1A source ZIP and hash: Validated in CI in [run 49914481785](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/49914481785).
- Early CP1A ramdisk layout/module names: inspected from the factory audit artifact.
- CP1A kernel compile: not yet confirmed successful.
- CP1A stock-vs-built ABI gate: not yet passed.
- CP1A kernel-matched Halium initramfs: not yet built and validated.
- Physical boot: not tested.

All requested hardware features remain Untested.