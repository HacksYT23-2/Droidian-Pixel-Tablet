# TangorPro Droidian port notes

Last updated: 2026-12-16

## Goal and guardrails

Build flashable Droidian (Phosh) artifacts for Google Pixel Tablet `tangorpro` (Tensor G2 / GS201, arm64, 8 GB RAM) using GitHub Actions only. Stay on the Halium/Droidian route. No binaries in git. Do not create placeholder images or claim boot success without device evidence.

User reports Android 16 currently installed and an unlocked bootloader. The chosen stack is Halium 13, Android API 33 GSI integration and Droidian Phosh. Do not downgrade firmware or bootloader. Never write to the tablet unless the user has reviewed the exact command, impact and recovery plan and then explicitly approves.

## Critical version compatibility finding

The requested factory package is `CP3A.261005.002.A1`, filename `tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip`.

Google's official factory page identifies this build as **Android 17.0.0**, not Android 16. Official URL:
`https://dl.google.com/dl/android/aosp/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip`

Google-published SHA-256:
`09b4f2ca8cbfe6f82eb5f07b3d87b2f532829ea68ee877fdd7ca4364e7b07df2`

Google's official factory table also lists the Android 16 TangorPro package:
- Build: `CP1A.260505.005` (Android 16.0.0).
- Official URL: `https://dl.google.com/dl/android/aosp/tangorpro-cp1a.260505.005-factory-75e3f7d4.zip`
- Google-published SHA-256: `75e3f7d4bbe3a5e2648ee1f79c0f5d4231021cf0a1bda142724536d1d4713660`.
- New workflow: `.github/workflows/factory-android16-audit.yml`.
- Runs #1 `49769446695` and #2 `49769478220` are auditing the Android 16 package, including split boot headers, kernel release, DLKM modules and vendor VINTF.

The exact Android 13 / Linux 5.10 kernel manifest branch exists:
`android-gs-tangorpro-5.10-android13-qpr3`.

Google separately lists `android-gs-tangorpro-6.1-android16`. Do not combine 5.10 Android 13 modules with 6.1 Android 16/17 vendor modules.

**Compatibility gate:** the selected Android 13 / 5.10 kernel and Halium 13 userspace are different generations from the CP3A Android 17 factory stack. We may compile the 5.10 candidate, but must not label it flashable with CP3A boot/vendor files or copy 6.1 modules into it. Compare actual kernel and DLKM versions before packaging. If the tablet is actually Android 16, its installed build ID and matching factory image still need confirmation. Never recommend firmware downgrade.

## Official references

- Google factory images: https://developers.google.com/android/images
- Google kernel manifest refs: https://android.googlesource.com/kernel/manifest/+refs
- Exact Android 13 TangorPro manifest: https://android.googlesource.com/kernel/manifest/+/refs/heads/android-gs-tangorpro-5.10-android13-qpr3/default.xml
- Droidian kernel compilation: https://github.com/droidian/porting-guide/blob/master/kernel-compilation.md
- Droidian porting overview: https://docs.droidian.org/docs/porting/
- Halium first steps: https://docs.halium.org/en/latest/porting/first-steps.html
- Droidian rootfs builder: https://github.com/droidian-images/droidian
- Droidian rootfs templates: https://github.com/droidian-releng/rootfs-templates
- Official Droidian Android API 33 GSI package: https://github.com/droidian/android-system-gsi-33-bin

The official Droidian GSI rootfs recipe integrates `android-system-gsi-33:arm64` and the API 33 Hybris adaptation package. The package source (`https://github.com/droidian/android-system-gsi-33-bin`) identifies its upstream image as the UBports CI Halium 13.0 arm64 artifact at `https://ci.ubports.com/job/UBportsCommunityPortsJenkinsCI/job/ubports%252Fporting%252Fcommunity-ports%252Fjenkins-ci%252Fgeneric_arm64/job/halium-13.0/517/artifact/halium_halium_arm64.tar.xz`. The package extracts `android-rootfs.img` into `/var/lib/lxc/android/`. The Phosh rootfs is being built using Droidian's official rootfs builder, so this official GSI package is bundled during rootfs creation rather than downloaded from an unverified mirror.

## Factory image audit: first successful pass

Workflow: `.github/workflows/factory-audit.yml`

Run #1 (`49766141451`) completed successfully. Its downloaded artifact was inspected locally.

Verified:
- Factory ZIP size: **3,832,276,946 bytes**.
- SHA-256 exactly matched Google's published value:
  `09b4f2ca8cbfe6f82eb5f07b3d87b2f532829ea68ee877fdd7ca4364e7b07df2`.
- Inner archive: `image-tangorpro-cp3a.261005.002.a1.zip`.
- Inner archive includes separate `system_dlkm.img` and `vendor_dlkm.img`, not just a monolithic `super.img`.
- Also includes `boot.img`, `init_boot.img`, `vendor_boot.img`, `vendor_kernel_boot.img`, `dtbo.img`, `vbmeta.img`, `vbmeta_system.img`, `vbmeta_vendor.img`, `system.img`, `vendor.img`, `product.img`, `system_ext.img`, `system_other.img`, `super_empty.img`, `pvmfw.img`, and firmware/bootloader images.
- `boot.img`: 64 MiB, Android boot header v4, kernel size 16,637,222 bytes, ramdisk size 0.
- `init_boot.img`: 8 MiB, Android boot header v4, ramdisk size 2,714,535 bytes.
- `vendor_boot.img`: 64 MiB, vendor boot header v4, page size 2048.
- `vendor_kernel_boot.img`: 64 MiB, vendor boot header v4, page size 2048.
- `dtbo.img`: 16 MiB.
- AVB images present: vbmeta (12 KiB), vbmeta_system (8 KiB), vbmeta_vendor (4 KiB).
- Extracted stock kernel release strings identify **`6.1.162-android14-11-g9dd05ae3a1de-ab16261587`**.

These are actual results from the downloaded CP3A package, not assumptions.

Additional boot-chain facts from the verified archive:
- `android-info.txt` requires board `tangorpro`, partition `vendor_kernel_boot`, and bootloader version `tangorpro-17.0-15902555`.
- `fastboot-info.txt` lists boot, init_boot, dtbo, vendor_kernel_boot, pvmfw, vendor_boot, vbmeta, vbmeta_system, vbmeta_vendor, then fastbootd logical partitions system, system_dlkm, system_ext, product, vendor, vendor_dlkm and system_other on the other slot.
- `vendor_boot.img` unpacks to a 21,086,222-byte vendor ramdisk plus 77-byte bootconfig; its header reports DTB size 0.
- `vendor_kernel_boot.img` unpacks to a 5,852,981-byte vendor ramdisk and an 886,583-byte DTB; its header reports bootconfig size 0.
- `vendor_dlkm.img` is 54,669,312 bytes and identified as an ext filesystem image.
- `system_dlkm.img` is 11,726,848 bytes and identified as an ext filesystem image.
- The archive has separate system/product/vendor/system_ext/system_other images and a small `super_empty.img`; it does not contain a monolithic `super.img`.

The revised factory audit completed successfully and extracted the module sets:
- `vendor_dlkm`: 319 modules.
- `system_dlkm`: 59 modules.
- All 59 `system_dlkm` modules have vermagic `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`.
- `vendor_dlkm`: 59 modules have that same vermagic, 259 have `6.1.162-android14-11-gd7a0a08e0e15-ab16261946`, and one has `6.1.75-android14-11-g5dc2bc296647-ab11690398`.
- No stock DLKM module is a 5.10 module.
- Relevant vendor module names include `synadhd.ko`, `goog_touch_interface.ko`, `nvt_touch.ko`, `gs-panel.ko`, `gs-drm-connector.ko` and `mali_kbase.ko`.

This confirms the CP3A package's stock kernel and module ecosystem are 6.1.162 / 6.1.x, not 5.10. It is direct evidence that Android 13 / 5.10 modules cannot be substituted into the supplied factory DLKM images.

### Factory workflow attempts
- Run #1 `49766141451`: success; checksum and boot header/kernel release inspection succeeded.
- Runs #2-#4 were workflow-validation failures after adding cache/module-inspection steps. Cause: invalid workflow-level runner context in a job env field. Fixed by using static `/tmp` paths and a literal cache key.
- Run #5 `49767426646`: checksum, archive inventory, image extraction, header inspection and all three AOSP boot unpacks succeeded. The step failed only at the kernel-release grep because its regular expression was over-escaped; the module inspection was skipped. The actual kernel release had already been independently extracted in run #1 as `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`. Run #6 `49767833175`: success. Corrected kernel-release regex, unpacked all split boot images, extracted both DLKM images and recorded module counts/vermagic.
- Run #7 `49768850384`: checksum and archive inventory succeeded; vendor.img was identified as an ext filesystem, but the vendor metadata extraction failed because the destination subdirectories for `debugfs rdump` had not been created. Run #8 is queued with explicit destination directories.

## Successful generic Phosh rootfs validation

- Rootfs validation run #7 `49772799396` passed the rootfs archive checksum and ZIP integrity checks.
- Extracted `data/rootfs.img`: ext4, 4,395,630,592 bytes (see report); `e2fsck -fn` passed all five filesystem checks.
- Embedded `/var/lib/lxc/android/android-rootfs.img`: ext filesystem image, 425,861,120 bytes; `e2fsck -fn` passed.
- Installed packages confirmed: `droidian-phosh-full`, `phosh`, `phoc`, `phosh-mobile-settings`, `phosh-osk-stevia`, `adaptation-hybris-api33`, `adaptation-hybris-api33-phone`, and `android-system-gsi-33`.
- Phosh executable paths include `/usr/bin/phosh-session` and `/usr/libexec/phosh`; Phoc binary is `/usr/bin/phoc`.
- Validation report artifact ID: `16985698128`. This confirms the generic Phosh rootfs is real and internally consistent; it is still not TangorPro-specific.

## Successful 5.10 kernel build and validation

- Kernel build run #18 `49767658244` completed successfully from Google's Android 13 TangorPro 5.10 manifest branch. Artifact ID: `16985543168`, name `tangorpro-android13-5.10-kernel-modules-48b801804d87294937dee3c2bd79dddffbe6d596`.
- GKI kernel release in `Image`: `5.10.157-android13-4-g776d0a76f6aa`.
- Device module vermagic suffix: `5.10.157-android13-4-g6e771b230c52`. Both share KMI `5.10-android13-4`; AOSP's GKI KMI policy allows different SCM suffixes while the KMI version remains the same.
- 239 modules built: 185 in `vendor_kernel_boot.modules.load`, 54 in `vendor_dlkm.modules.load`, zero in `system_dlkm.modules.load`. The generated system_dlkm image is intentionally empty for this build output; do not reuse stock 6.1 system_dlkm modules.
- Key 5.10 modules present: `synadhd.ko`, `goog_touch_interface.ko`, `nvt_touch.ko`, `mali_kbase.ko`, `exynos-drm.ko`, `panel-boe-ts110f5mlg0.ko`, `panel-csot-ppa957db2d.ko`, and `usb_f_rndis.ko`.
- Generated images: `boot.img` (Android header v4, 64 MiB), `vendor_kernel_boot.img` (vendor header v4, includes DTB and early module ramdisk), `dtbo.img` (7 overlays), `vendor_dlkm.img` (~35 MiB), and `system_dlkm.img` (~283 KiB).
- Kernel validation run #5 `49772215533` passed image-header, DTBO, KMI, module placement and key-driver checks. It also found that the generated `vendor_dlkm.img` does not contain `/etc/init.insmod.tangorpro.cfg`; that stock device-specific module-init file must be adapted and injected before packaging.

## Required vendor adaptation identified from CP3A

- Stock `vendor_dlkm/etc/init.insmod.tangorpro.cfg` explicitly loads `synadhd.ko`, `snd-soc-cs35l41-spi.ko`, and `nvt_touch.ko`. The 5.10 build has `synadhd.ko` and `nvt_touch.ko`, but not the SPI codec module; it has `snd-soc-cs35l41-i2c.ko` instead. The adapted init config must not request the absent SPI module. Audio is outside the initial acceptance target.
- Stock CP3A `vendor/bin/init.display.sh` loads `exynos-drm`, the selected panel driver, then `gs-drm-connector` and `gs-panel`. Those last two modules are absent from the 5.10 build; the 5.10 driver stack instead includes `exynos-drm` and panel-specific modules. Patch the vendor script for the 5.10 stack before using this vendor image.
- The built 5.10 DTBO contains BOE `boe,ts110f5mlg0` and CSOT `csot,ppa957db2d` panel overlays. The build includes matching panel modules. Do not hardcode a panel default until the actual `ro.boot.primary_panel_drv` source/selected panel is identified.
- Factory audit workflow now also extracts vendor `build.prop` and the `init_boot.img` ramdisk to locate the panel selection property.

## Preliminary CP3A vendor/HAL inspection

Run #8 `49768874185` extracted most vendor metadata before failing on ownership preservation in `debugfs rdump`. The files are present in its diagnostic artifact and were inspected locally. The retry now runs `debugfs` as root and checks the correct nested VINTF path.

Observed:
- Device manifest `target-level="7"`. AOSP's FCM table maps level 7 to Android 13/T; Android 16 supports vendor FCM levels 6, 7, 8, 202404 and 202504. This is positive evidence that the Android 16 framework can interoperate with an API33/Android13 vendor interface. It makes the Halium 13/API33 GSI plausible at the VINTF layer, though actual GSI boot still needs validation.
- AOSP notes that a vendor manifest may declare HAL versions newer than its target FCM, so the composer3 AIDL v5 entry still needs compatibility validation against the API33 GSI/libhybris client.
- Graphics service is `android.hardware.graphics.composer3` AIDL version 5; allocator is AIDL version 2. Android introduced the AIDL HWC3 interface in Android 13. Upstream libhybris has an AIDL composer3 path for Android 13+, but the exact Droidian/libhybris build and service-version compatibility must be validated.
- Google display extension `com.google.hardware.pixel.display` is present.
- Touch service `com.google.input.ITouchContextService` is present. Stock vendor modules include `goog_touch_interface.ko` and `nvt_touch.ko`.
- Stock vendor module `synadhd.ko` is the Wi-Fi driver candidate; the VINTF manifest includes Wi-Fi supplicant and hostapd services.
- `init.gs201.rc` starts the display initialization service and waits for common vendor modules to load.
- `init.gs201.usb.rc` configures USB gadget functions including RNDIS, a promising path for SSH over USB networking.

This is configuration evidence only, not proof that display, touch or Wi-Fi work under Droidian. Compare these services and module requirements with the Android 16 CP1A factory package and the built 5.10 module set.

## Kernel build

Workflow: `.github/workflows/tangorpro-build.yml`

Main uses exact branch:
`android-gs-tangorpro-5.10-android13-qpr3`.

The manifest provides top-level `build_tangorpro.sh` and the matching Google module source projects. The source manifest includes kernel/common, kernel/gs, the TangorPro device project, and Google AOC/AOC IPC, display, GPU, GXP GS201, touch, WLAN (BCMDHD 4389) and other module sources.

The workflow:
- Caches `kernel/.repo` and `kernel/out`.
- Syncs the exact pinned manifest.
- Validates TangorPro build entrypoint and matching module sources.
- Invokes `build_tangorpro.sh`.
- Audits final Kconfig, output images and module artifacts.
- Uploads diagnostics and successful dist outputs.

Run #8 `49764786781` and run #10 `49765257555` synced the Android 13 branch and passed source-layout validation; their build steps were still running at the last poll.
Run #17 `49766476164` was cancelled when documentation commits retriggered the build. The workflow path filter has since been tightened so documentation-only changes do not restart kernel builds. Run #18 `49767658244` is the current main-branch Android 13/5.10 build attempt; it is running the exact manifest sync.

The obsolete Android 16/6.1 run #12 failed during Bazel analysis because Google's internal FIPS prebuilt URL returned HTTP 404 for `fips140.ko`. It is not the selected target and must not be used for artifacts.

**Halium config integration still needs proof:** `droidian/tangorpro.fragment` requests `CONFIG_CGROUP_DEVICE`, `CONFIG_CGROUP_PIDS`, `CONFIG_PID_NS`, and `CONFIG_USER_NS`. Droidian's guide documents `KERNEL_CONFIG_USE_FRAGMENTS=1` in its Debian kernel packaging method, with the fragment under the kernel source's `droidian/` directory. The Google Bazel build integration must be inspected and final .config verified. Do not assume the fragment is active merely because it exists in this repository.

## Droidian Phosh rootfs

Workflow: `.github/workflows/rootfs-build.yml`

Run #1 `49765490965` failed because current Phosh packages required `libaccountsservice0 >=23.13.9`, while only the Droidian rolling source was enabled and no Debian package candidate was available.

Rootfs attempts and fixes:
- Runs #1-#3 confirmed the dependency resolution failure.
- Runs #4-#7 failed while inserting an extra Debian Trixie source into the checked-out rootfs template. The first exact-string patch missed because the current Droidian submodule passes `{{ $droidian_version }} {{ $droidian_variant }}` to the cleanup script. A second regex patch also had an escaping bug.
- Current workflow commit `f0cb17472bf5c1f73a15c3add68ddfb191e7bc67` uses a literal-dot regex and `chr(10)` to locate the actual cleanup action, then inserts Debian Trixie and Trixie security sources immediately after repository cleanup. It verifies `apt-cache policy libaccountsservice0` before continuing.
- Run #8 `49767534655` failed during the optional `droidian-extras` package install. The official Halium GSI package (113 MB), `droidian-phosh-full`, phone packages and devtools all installed successfully. The extras metapackage failed because its optional Qt5/Qt6/VPN/browser add-ons could not be resolved, including `qtwayland5` and `libqt5waylandcompositor5`.
- Run #9 `49768470618` failed in the workflow patch step because the Python block string was built with an escaped literal newline rather than a real newline.
- Current rootfs workflow commit `6bc209a4cf2eb0d4fbb847a06548bca5899e82e5` uses `chr(10)` for the exact block and removes only the optional `droidian-extras` install action. It keeps `droidian-phosh-full`, API33 phone packages, the official GSI and devtools. Run #10 `49768538151` completed successfully.
- Verified build output inventory: `droidian-OFFICIAL-phosh-phone-rootfs-api33-arm64-next_20261216.zip`, 1,492,312,352 bytes. The workflow created `SHA256SUMS` and uploaded artifact ID `16985650365` (artifact digest `b22f352fc0f4b4037c07e4039baa141504ba3ed44d48ae03f547540387df2b8f`).
- The build log confirms official `android-system-gsi-33:arm64` version `13.0.0+r47.20250407.ubports.517+git20250407200008.4367ed2.next.production` was fetched (113 MB) from `http://releases.droidian.org/snapshots/next/rolling/main` and installed. This package includes the UBports Halium 13.0 arm64 GSI from CI job 517.
- This is a **generic Phosh/API33 rootfs**, not yet a TangorPro-specific flashable image. The device adaptation, kernel/DTB/boot chain, DLKM images and partition packaging remain.
- Validation workflow `validate-rootfs.yml` run #1 `49770702525` is queued to download the artifact from run #10, check SHA256SUMS, test ZIP integrity and inventory its contents.

The official builder's base suite is Droidian `rolling`; do not replace it with a Debian suite. Debian Trixie is added as an additional archive after the bootstrap cleanup so Phosh dependencies can be resolved. The output directory is mounted at the builder's expected `/buildd/out` path and checksummed after success.

## Current plan

1. Complete the verified factory audit and record all partition sizes, metadata, boot headers, kernel release, DLKM module paths and vermagic.
2. Complete the exact Android 13 / 5.10 kernel and matching Google module build. Inspect the actual build script/config path and verify Halium config options in the final .config.
3. Compare the 5.10 outputs against the CP3A 6.1.162 factory kernel and DLKM modules. The observed version mismatch is a serious incompatibility; do not mix generations.
4. Confirm whether the tablet's actual Android 16 installation matches the supplied CP3A package. The supplied CP3A package is Android 17.
5. Finish official Droidian Phosh/API33 rootfs build and verify image type, architecture, size and checksums.
6. Build TangorPro adaptation only from inspected device files: init, fstab, udev, properties, permissions, firmware, module loading, display, touch and Wi-Fi.
7. Assemble only boot-related images that match the actual device boot chain and kernel generation. Verify boot, init_boot, vendor_boot, vendor_kernel_boot, dtbo, vbmeta, vendor_dlkm and system_dlkm as applicable.
8. Publish validated artifacts and checksums. Write `FLASH.md` with exact partition order, backups and recovery for every changed partition only after compatibility is proven.
9. Stop before any flash/erase/slot write. Show exact commands, impact and recovery and wait for explicit approval.

## External access constraints

GitHub Actions can download the public Google factory archive and source. This session cannot directly access the user's local `~/Downloads` directory or the physical tablet. The public factory audit downloads the exact CP3A package independently.

If the installed Android 16 build needs confirmation, phone-only steps are:
1. Open Settings.
2. Tap About tablet.
3. Tap Android version.
4. Read Android version and Build number.

No action on the tablet is required yet. No partition has been written.

## Latest CI failure analysis and corrections (2026-12-16)

- Kernel build run #23 `49772317729` compiled successfully but its post-build config audit failed. The actual logs showed the generic GKI config had all the main Halium features enabled, but the old audit wrongly demanded device-only `CONFIG_USB_CONFIGFS_RNDIS=m` from the GKI core config as well. The TangorPro device config had RNDIS as a module. The audit now checks shared GKI options in both generated configs and RNDIS only in the TangorPro `gs-google/.config`.
- The audit also demanded `CONFIG_DEVPTS_MULTIPLE_INSTANCES`, which was obsolete in the 5.10 kernel (the feature was removed from Kconfig in 2016 and is now inherent). Removed that false requirement and set `CONFIG_UNIX98_PTYS=y` instead.
- Kernel workflow post-build audit has been repaired; however recent pushes produced workflow-file failures without a runner job. Added an actionlint workflow to diagnose the YAML syntax itself and made it run on main commits. Check that result before further build changes.
- Android 16 factory audit run #10 `49914481785` uses official CP1A.260505.005, SHA-256 `75e3f7d4bbe3a5e2648ee1f79c0f5d4231021cf0a1bda142724536d1d4713660`. Earlier run #9 `49773361021` failed because several debugfs commands accidentally used the Android 17 vendor image temp path instead of the CP1A raw vendor image. Corrected the path. Also corrected the init_boot unpack tool path to the cloned AOSP mkbootimg script.
- Android 17 factory audit run #16 `49914492710` has the same init_boot tool path corrected.
- No tablet partition has been written. Kernel/rootfs artifacts are not yet assembled into a device-specific, verified flashable set.

## Kernel workflow syntax repair and official adaptation package template

- Actionlint run #4 `49914853073` passed syntax/expression validation for the repaired kernel workflow. Earlier malformed push-triggered runs #29-#32 had no runner job because the YAML contained orphaned duplicate tail lines. Actionlint run #1 `49914688406` pinpointed the issue at line 172; the duplicated tail was removed.
- Kernel build run #33 `49914853149` is running with the corrected final config audit: no obsolete `CONFIG_DEVPTS_MULTIPLE_INSTANCES` check; `CONFIG_UNIX98_PTYS=y` is required; RNDIS is checked only in the TangorPro device config, not GKI core.
- Added `.github/workflows/adaptation-template.yml` to generate the official Droidian device package skeleton for `google/tangorpro`, arm64, API33, Phosh/phone variant, then build its Debian adaptation package and upload source/deb/checksum artifact.
- This generated package is only a packaging scaffold. It marks device-specific fstab, init, udev, firmware, kernel package, display, touch and Wi-Fi adaptation as pending. It is not a ready-to-flash adaptation.
- Droidian's official guide states the adaptation package must contain device-specific configs/custom binaries/scripts; its kernel guide requires a Halium-compliant kernel and proper initramfs. Generic API33 rootfs needs a real TangorPro adaptation and matching boot images before installation.
- Factory audit #16 `49914492710` (Android 17 CP3A) and #10 `49914481785` (Android 16 CP1A) are still in progress with corrected inspection/unpack paths.
- No tablet partition has been written. No device-specific flashable package has been produced yet.

- Adaptation template workflow commit `b2a7ed052907b0c3df10984a19086193b417a4ce` now also triggers on NOTES updates so the generated package skeleton build can be exercised automatically.

## Adaptation skeleton CI attempt

- Adaptation template run #1 `49915135327` successfully ran the official Droidian generator for google/tangorpro API33 and generated the expected Debian package structure, package control/rules/install files, community GPG public key and official device template/submodules.
- It failed at `dpkg-buildpackage` because the generated skeleton omitted `debian/changelog`. This is a packaging metadata issue, not a generator failure. Workflow commit `0b658f5415987b0c5928f550208eb81627f94b36` adds a Debian changelog with a build-time timestamp before package build; a retry is triggered.
- Keep the generated private signing key out of public artifacts. The workflow artifact only uploads the adaptation package source and public key plus the built package and report.

## Successful Android 16 CP1A factory audit

- Android 16 factory audit run #10 `49914481785` completed successfully. Google factory ZIP SHA-256 `75e3f7d4bbe3a5e2648ee1f79c0f5d4231021cf0a1bda142724536d1d4713660` verified; build `CP1A.260505.005` is Android 16.0.0.
- The unpacked stock `boot.img` uses Android boot header v4, kernel size 16,577,818 bytes, ramdisk 0. `vendor_boot.img` and `vendor_kernel_boot.img` are vendor header v4, page size 2048; vendor kernel boot contains 886,583-byte DTB and ~5.83 MB vendor ramdisk.
- CP1A kernel release is `6.1.145-android14-11-gfa1d6308d1fe-ab14691759`, matching Android 14 GKI 6.1 vendor modules. This confirms the user's reported Android 16 firmware still has a 6.1 kernel stack, not 5.10.
- CP1A audit run #10 and Android 17 CP3A run #16 both succeeded after fixing vendor temp path and init_boot unpack path.
- The requested 5.10 build remains a different generation. No 5.10 kernel or module set has been proven compatible with the 6.1.145 Android 16 vendor stack; packaging must preserve this compatibility warning and cannot claim a bootable tested OS.

- Adaptation template run #5 `49915329354` advanced through the official generator and package metadata, then failed at dpkg build due to missing native `build-essential` and a changelog trailer that lost its required leading space in the YAML heredoc. The workflow now installs build-essential and preserves the Debian trailer indentation; retry will confirm package build.

- Added `.github/workflows/vendor-adaptation-analysis.yml`: it downloads the verified CP1A stock HAL audit and prior successful 5.10 kernel artifact, inventories stock display/init/Wi-Fi/touch/USB wiring, extracts module references and compares them against the built 5.10 module set. This is an evidence-gathering CI job; it doesn't flash or fabricate a device adaptation.

- Adaptation template run #8 `49915661651` passed changelog parsing and all dh clean/build/binary stages, but dpkg-buildpackage ended with "binary build with no binary artifacts found." The package skeleton is target Architecture arm64 while the runner is amd64. Updated the build command to target arm64 with `dpkg-buildpackage -a arm64`; retry will verify whether Debian package artifacts are emitted.

- Vendor adaptation analysis run #3 `49915984834` successfully downloaded the CP1A factory audit and prior 5.10 kernel artifacts, but the inspection step assumed the artifact's upload root was nested under `factory-audit/`. GitHub's artifact flattening strips that prefix, so the files were at `stock-audit/vendor-inspection` and `stock-audit/dlkm-metadata`. Fixed the paths and added ext4 extraction of the 5.10 `vendor_dlkm.img` to compare real module filenames. Retry is queued.

- Vendor adaptation analysis run #5 `49916190398` passed artifact downloads, stock file extraction, and generated a report. The module comparison reported some stock modules missing even though the inventory listed them, due to a double-escaped newline in the module name list causing multiple filenames to be treated as one line. Corrected the printf newline in workflow commit `904d480518188d34d0eb2dc0539ca3d02bb0c62c`; a retry will provide reliable comparison.
- CP1A extracted stock `init.display.sh` selects `ro.boot.primary_panel_drv` and loads `exynos-drm.ko` plus that selected panel driver. Its default if the property is absent is `panel-samsung-emul`. Stock init module config loads `synadhd.ko`, `snd-soc-cs35l41-spi.ko`, and `nvt_touch.ko`; stock module load list includes `gs-panel.ko` and `goog_touch_interface.ko`.
- The 5.10 build artifact contains TangorPro-specific `synadhd`, `nvt_touch`, `goog_touch_interface`, `usb_f_rndis`, `exynos-drm`, BOE `panel-boe-ts110f5mlg0` and CSOT `panel-csot-ppa957db2d`. The stock `gs-panel` and `gs-drm-connector` modules do not appear in the built 5.10 module inventory, so the stock Android init/module loading script requires adaptation before display bring-up can be claimed.

## Official adaptation package and Halium initramfs build

- Official Droidian adaptation package template run #10 `49915963646` succeeded. It generated the official google/tangorpro API33 adaptation skeleton and built an arm64 Debian package artifact ID `17053980717`, SHA-256 `b21004b6ea06ab1cf032ecfd05ed603a495a39e7a355b764336d86451c41906d`. This is package structure only, not functional hardware adaptation.
- Added `.github/workflows/halium-initramfs-build.yml` to obtain the official `linux-initramfs-halium-generic:arm64` package from Droidian's build-essential container, extract the generic Halium initramfs, checksum it, and verify that the previously built 5.10 kernel boot artifact is available. The workflow is triggered by this NOTES update.
- Kernel build run #33 `49914853149` has synced the exact Google branch, passed source/config integration checks, and is compiling TangorPro kernel/modules. Its build and final config validation are still pending.
- Vendor adaptation analysis run #5 `49916190398` succeeded; artifact ID `17053306885`. It extracted stock init scripts, DLKM module lists, the 5.10 module inventory and a comparison report. Fixed a double-escaped newline in module name parsing for the next run.
- Android 16 stock CP1A's `init.display.sh` reads `ro.boot.primary_panel_drv` and modprobes `exynos-drm.ko` plus that property-selected panel module; default fallback is `panel-samsung-emul`. Its device module init config requests `synadhd.ko`, `snd-soc-cs35l41-spi.ko`, and `nvt_touch.ko`. The 5.10 build includes the Wi-Fi, touch, RNDIS, BOE/CSOT panel and Exynos DRM driver modules, but does not contain stock `gs-panel.ko` or `gs-drm-connector.ko`. Device init must be adapted to the 5.10 module set and exact panel property before any display boot claim.

- Vendor adaptation analysis run #6 `49916564438` succeeded after fixing filename newline handling; artifact ID `17054331618`. Verified stock module init references `nvt_touch.ko`, `snd-soc-cs35l41-spi.ko`, `synadhd.ko` are all present in the 5.10 build, and it includes `goog_touch_interface.ko`, `usb_f_rndis.ko`, `exynos-drm.ko`, BOE and CSOT panel drivers. It does not include stock `gs-panel.ko` or `gs-drm-connector.ko`, so stock graphics module loading needs a deliberate adaptation.
- The CP1A audit artifact includes compressed `unpacked-init-boot/ramdisk` (LZ4 legacy format). Analysis workflow commit `317fb7eacf97af7976408a2b08ece7a1a79a9eef` now decompresses and unpacks this ramdisk, then searches init scripts for the panel selection property and default; this should resolve the correct display panel instead of guessing BOE vs CSOT.

- Vendor analysis run #7 `49916937219` successfully downloaded and inventoried the CP1A audit plus 5.10 modules, then failed only when unprivileged cpio tried to create the stock init_boot ramdisk's Android device nodes. LZ4 decompression and CPIO listing had succeeded. Updated the analysis step to extract as root and chown the report tree; retry will search the unpacked init_boot for panel selection and boot properties.
- The official Halium initramfs artifact from run #1 `49916680206` is a real 16,850,218-byte gzip initramfs (48.4 MB uncompressed), SHA-256 `94a1b6a3633d401e44ef2cbba293223982c007bbc540373073063a7b3805102b`. The stock CP1A init_boot partition image is 8 MiB, so this full initramfs cannot be copied into init_boot as-is; packaging needs a boot-flow solution that fits partition limits and preserves Android boot-chain expectations.

- Added `.github/workflows/rootfs-installer-inspect.yml` to download the successful 1.46 GB generic Phosh rootfs artifact and extract its exact recovery `setup.sh`/updater-script, then report which partitions it flashes. This is needed before safely extending the recovery installer to TangorPro's extra `vendor_kernel_boot`, `vendor_dlkm`, `system_dlkm` and `init_boot` partitions.

- Generic Droidian rootfs installer audit run #1 `49917981186` passed; artifact ID `17054801908`. The ZIP contains only META-INF recovery scripts, tools/busybox, and data/rootfs.img. Its setup.sh moves rootfs.img into userdata, mounts it, resizes it to 8GB, and creates the Halium android-rootfs symlink. It flashes boot, dtbo or vbmeta only if those images exist under /r/boot; none are present in this generic ZIP, so it does not flash generic kernel images. The candidate guide now explicitly separates rootfs installation from the custom boot image flashing.
- Candidate image packaging workflow `.github/workflows/candidate-images.yml` was added to repack the 5.10 boot image, create empty v4 init_boot, repack stock CP1A vendor_boot with the official Halium initramfs, copy matching 5.10 vendor_kernel_boot/DTBO/vendor_dlkm/system_dlkm, include stock recovery images and exact partition size checks, and produce FLASH.md plus SHA256SUMS. It is still experimental and has not been hardware boot-tested.
- Actionlint run #19 `49918571241` found ShellCheck warnings in candidate and vendor analysis scripts (unsafe find/cp glob and sudo redirection/append style). Fixed with null-delimited xargs, non-sudo debugfs read and grouped file writes; workflow lint now includes vendor adaptation analysis.
- No tablet writes have occurred.

## Candidate image packaging CI corrections

- Candidate packaging run #2 `49918498602` failed during validation because the loop passed DTBO (not an Android boot image) to AOSP unpack_bootimg; run #3 `49918560702` used the fix and proceeded.
- Candidate packaging run #4 `49918702413` failed when the first checksum pass tried to hash the stock-backup directory. Replaced it with null-delimited recursive file hashing; candidate run #5 `49918844410` is using that fix.
- Actionlint run #20 `49918702297` and #21 `49918830016` failed on ShellCheck warnings from the previous workflow revisions (find/cp safety and privileged cpio redirection). Those lines are now fixed; the current lint run will check the updated workflows.
- Candidate image guide was cleaned: rootfs ZIP is installed in recovery first (its setup script does not flash kernel images), then the boot/DLKM images are flashed. Stock images for boot, init_boot, dtbo, vendor_boot, vendor_kernel_boot, vendor_dlkm, system_dlkm and vbmeta chain are included for recovery. CI has not executed any flash/erase/slot-change command.
- Workflow triggers for large rootfs downloads were narrowed so NOTES-only commits don't cause unnecessary 1.46GB downloads. Candidate and initramfs package jobs now run only on their own workflow/source changes.
- Kernel build run #33 `49914853149` remains in progress in Google's TangorPro 5.10 build step. Vendor adaptation analysis run #8 `49917526836` remains in progress while extracting stock init_boot ramdisk and matching display properties.

## Kernel build run #33 result and RNDIS config correction

- Kernel run #33 `49914853149` completed the Google TangorPro 5.10 kernel/module compile and image generation successfully, but its post-build audit failed because the audit looked for the device config at the wrong path. The real generated configs are `kernel/out/mixed/device-kernel/private/gs-google/.config` (device) and `kernel/out/mixed/android13-5.10/aosp/.config` (GKI).
- The device config had all core Halium options, but no `CONFIG_USB_CONFIGFS_RNDIS` entry. The earlier fragment incorrectly declared this bool as a module. Linux 5.10 Kconfig defines `CONFIG_USB_CONFIGFS_RNDIS` as bool and `CONFIG_USB_F_RNDIS` as tristate; corrected to `CONFIG_USB_CONFIGFS_RNDIS=y` and `CONFIG_USB_F_RNDIS=m`, with post-defconfig `--enable USB_CONFIGFS_RNDIS --module USB_F_RNDIS`.
- Kernel workflow now audits the actual generated device config path and both correct RNDIS symbols, and copies both generated .config files into the diagnostics artifact for future inspection. A fresh full build is triggered by these changes; previous run's images are not promoted because its audit failed.

## First candidate boot-image packaging success

- Candidate packaging run #8 `49919170122` succeeded using the earlier successful 5.10 kernel artifact #18, the CP1A stock boot metadata, official Halium initramfs and generic Phosh rootfs artifact. Candidate image artifact ID `17054644209` (226,024,663 bytes), archive SHA-256 `8dc6c0ebbc4ab8569118d2f218a27584036f1b421598ccc0abc3c2418922a186`.
- It produced Android boot header v4 images: boot 19,009,536 bytes; empty init_boot 4,096 bytes; vendor_boot with Halium platform ramdisk 16,859,136 bytes; vendor_kernel_boot 8,282,112 bytes; DTBO 1,873,664 bytes; vendor_dlkm 35,454,976 bytes; system_dlkm 282,624 bytes. All candidate sizes are smaller than the exact CP1A stock image sizes. vendor_dlkm and system_dlkm passed ext4 e2fsck checks.
- The repacked vendor_boot header is v4, page size 2048, product tangorpro, single platform ramdisk fragment named droidian, stock 77-byte bootconfig retained, DTB size 0 (DTB is in vendor_kernel_boot). The 5.10 boot image has no external ramdisk; Halium initramfs is in vendor_boot; init_boot is empty v4. This is an experimental boot flow and has not been tested on device.
- Rootfs artifact SHA-256: `b32ad17abc800bd1571357f1395f56dc447cbf330974e740e834f2d7e404e850`, size 1,492,312,352 bytes. It remains a separate artifact; candidate workflow records its hash.
- The candidate package was created from previous kernel artifact #18, not the newer run #33 (which compiled but failed config audit). Do not mark this candidate as final until the corrected RNDIS config is built, validated and repackaged.

- Vendor adaptation analysis runs #8 `49917526836` and #10 `49919010310` reached init_boot cpio extraction but stalled in recursive grep over the unpacked ramdisk, which contains special device nodes. Changed the property scan to use find -type f and grep only regular files, avoiding /dev/zero and other special-node hangs. New analysis run #11 is triggered.

- Refined the RNDIS config after checking Linux 5.10 Kconfig: CONFIG_USB_CONFIGFS_RNDIS is a bool that selects USB_F_RNDIS=y, so setting it y forces the function built-in and conflicts with the intended modular vendor-DLKM packaging. For Droidian configfs tethering, keep CONFIG_USB_CONFIGFS=y and CONFIG_USB_F_RNDIS=m; userspace can load usb_f_rndis.ko and instantiate the RNDIS configfs function. Removed the configfs RNDIS bool from the fragment and post-defconfig, and audit now checks CONFIG_USB_CONFIGFS=y, CONFIG_USB_F_RNDIS=m and the actual usb_f_rndis.ko module file.
- Kernel run #38 was triggered with the earlier RNDIS bool setting; it is not promoted. The correct modular RNDIS config is now committed (fragment 9359185, GKI config 87cefe5, workflow audit 63ed734) and triggers a fresh run #39.

## GitHub Release publishing

- Added `.github/workflows/publish-candidate-release.yml` to publish the successful experimental candidate package from workflow run #9 (`49919330409`, artifact ID `17054348947`) as a GitHub prerelease with archive SHA-256. Release notes clearly warn it is not physically boot-tested and is based on a previous successful kernel build, not the latest corrected config audit.
- Publishing run #1 `49979396782` is queued: https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/49979396782
- No physical device writes were performed. This is a candidate release, not a working/validated OS image.
