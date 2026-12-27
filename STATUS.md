# TangorPro Droidian Port: Live Status

Last reviewed: 2026-12-27
Working branch: `ownership/tangorpro-full-port`
Base: `main` at `0c97bca1d6ad0578720eaaae6594da0c3e75eb0c`

## Project goal

Bring up Droidian/Phosh on the Google Pixel Tablet (`tangorpro`, Tensor G2 / GS201, arm64) with display, touch, GPU, Wi-Fi, Bluetooth, audio, charging, sensors, cameras, USB, suspend/resume and dock support.

No physical-device writes have been made by this project workflow. No feature is marked Working without actual tablet test evidence.

## Executive status

**Not yet a bootable or flashable device image.** The repository has successfully built several independent components, but it has not produced a validated, device-matched, boot-tested image set.

The main known compatibility issue is that the historical successful kernel build is Android 13 / Linux 5.10.157, while the newer audited factory baselines are Linux 6.1.x. A 5.10 kernel cannot load the newer factory's 6.1 kernel modules. The old candidate packaging path must not be used.

## Feature status

Status is based on available CI logs and source audits. There are no physical tablet test logs in the repository.

| Feature | Status | Evidence / missing proof |
|---|---|---|
| Display | Untested | Device display and panel drivers appear in stock audit, but no Droidian boot or rendered frame has been observed. |
| Touch | Untested | Stock touch modules/configuration identified; no input event or touchscreen test under Droidian. |
| GPU acceleration | Untested | Stock Mali and graphics components identified; no userspace EGL/GBM/DRM acceleration test. |
| Wi-Fi | Untested | Stock `synadhd` module and Wi-Fi services identified; no association/DHCP/network test. |
| Bluetooth | Untested | Kernel Bluetooth support/config options are present in an older 5.10 config; no radio, pairing or audio-profile test. |
| Audio | Untested | Stock audio module references exist; the older 5.10 artifact differs from the newer factory codec module set. No playback/capture test. |
| Charging | Untested | Power-supply/charger components appear in stock/kernel research; no charge current, USB-PD or battery reporting test. |
| Sensors | Untested | IIO/sensor references are present in older config research; no sensor enumeration or data test. |
| Cameras | Untested | Stock camera/V4L2 components are present in vendor research; no camera HAL, capture or encode test. |
| USB | Untested | Stock init scripts advertise gadget/RNDIS configuration and the older kernel built an RNDIS module; no USB gadget or host test under Droidian. |
| Suspend/resume | Untested | Kernel config has suspend support; no suspend, wake or repeated-resume test. |
| Dock | Untested | Pogo/dock-related kernel source is present in the Google kernel source family; no dock attach, charging, keyboard or accessory test. |

**No hardware feature is currently Working based on evidence in the reviewed logs.** This does not mean each feature is known to be broken; it means it has not been tested in the target OS on the physical tablet.

## Verified CI artifacts

The following are actual successful GitHub Actions runs on `main`:

| Component | Run | Result | What the result proves |
|---|---:|---|---|
| Android 13 TangorPro 5.10 kernel/modules | [50162928533](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50162928533) | Built | Google Android 13 5.10.157 kernel and associated modules compile. Not compatible with the newer 6.1 factory module set. |
| Generic Droidian Phosh/API33 rootfs | [50162951663](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50162951663) | Built | Generic ARM64 Phosh rootfs ZIP produced. Not a TangorPro device adaptation. |
| Generic Halium initramfs | [50162972839](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50162972839) | Built | Generic Halium initramfs extracted and checksummed. It is not yet integrated with a matching current kernel/boot chain. |
| Sparse userdata container | [50167003305](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50167003305) | Validated in CI | ext4 userdata image round-tripped through sparse-image conversion and passed filesystem checks. Not a complete installation image. |
| CP3A factory audit | [50179985975](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50179985975) | Validated in CI | Official factory ZIP checksum, split boot image headers, kernel release and stock DLKM inventories were inspected. No device was modified. |

The historical 5.10 candidate package workflows failed. Run [50132872374](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50132872374) reached packaging but failed its Halium UFS-module integration gate. Run [50008373231](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/50008373231) failed before packaging completion. The newer 6.1 workflow experiments on `step1/kernel-android16` produced immediate failed runs with zero jobs and no artifacts, so they provide no compiler/build evidence.

## Firmware and kernel compatibility

### Repository factory audit: CP3A.261005.002.A1

The repository's successful factory audit identifies this as Android 17.0.0 and reports:

- Stock kernel release: `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`.
- Stock `vendor_dlkm`: 319 modules, all 6.1.x.
- Stock `system_dlkm`: 59 modules, all matching the audited 6.1.162 release.
- Split Android boot v4, init_boot v4, vendor_boot v4 and vendor_kernel_boot v4 images, plus dtbo and AVB images.
- The official archive's `android-info.txt` identifies board `tangorpro` and bootloader `tangorpro-17.0-15902555`.

The successful Android 17 factory audit does not prove that this is the build installed on the user's tablet.

### Android 16 baseline in earlier repository records

The earlier CP1A.260505.005 factory audit identifies Android 16.0.0 and a 6.1.145 kernel. It is also incompatible with the 5.10.157 kernel artifact.

The user previously reported Android 16 installed. The currently installed build fingerprint/build number has not been verified in this task.

### Newer December 2026 build lead

A December 2, 2026 Google Pixel Community update lists CP4A.261205.008.B2 for Pixel Tablet. The repository subsequently downloaded the official factory ZIP from Google's AOSP download host and validated its published SHA-256 in CI run [52157092312](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52157092312): filename `tangorpro-cp4a.261205.008.b2-factory-0b18094c.zip`, SHA-256 `0b18094cabd834f3ef9b346425b52f666d608fa03ac7a681f480f7a62d31fc36`. The audited stock kernel release is in the `6.1.172-android14-11` family.

This validates CP4A as a reproducible reference factory baseline in CI; it still does **not** prove the user's physical tablet is running CP4A.

The published Google TangorPro kernel manifest refs currently expose `android-gs-tangorpro-6.1-android16`; no separate Android 17 TangorPro branch was found during this review. The manifest has a separate `aosp` project for `kernel/common` and a separate TangorPro device project. The TangorPro device project at this branch currently points to commit `cd669ce56d32a7577d74c5e2c83b31fb91e85e92`, dated June 7, 2025. Its branch history shows one substantive TangorPro device commit, which added the TangorPro DTS, panel, camera, audio, charging, battery, Type-C, touch, USB, WLAN and pogo sources. This is a useful device-source baseline, but it is not a current 2026 kernel baseline.

**New blocker confirmed by inspecting the actual source Makefile:** the manifest's `kernel/common` project at `android-gs-tangorpro-6.1-android16` identifies itself as Linux **6.1.124** (`VERSION=6`, `PATCHLEVEL=1`, `SUBLEVEL=124`). That is older than each inspected stock baseline:
- CP1A Android 16: 6.1.145
- CP3A Android 17: 6.1.162
- CP4A December 2026 Android 17: reported 6.1.172

Google publishes Android Common Kernel tags such as `android14-6.1.145_r00`, `android14-6.1.162_r00` and `android14-6.1.172_r00`. The 6.1.172 tag resolves to commit `fec170e6409ce49bc009a879fddb47f9a1ad9f01`, whose upstream version is explicitly Linux 6.1.172. This gives a credible source lead for a matching CP4A GKI core; it does **not** prove that simply replacing the manifest's `aosp` project with that tag preserves TangorPro's vendor-module ABI or exported symbols.

The next kernel experiment must therefore pin the TangorPro device tree and vendor module source projects from the Google TangorPro manifest, independently pin the common GKI tree to the exact stock 6.1 release tag, then compile and run KMI/symbol/vermagic/module-set checks. Any module build error or missing symbol is a hard failure; no candidate image may be assembled from mixed kernel generations. For CP4A, `android14-6.1.172_r00` is the first version-matched experiment. CP1A and CP3A need their own matching common-kernel tags if those are the device's actual installed builds.

**Compatibility decision:** do not combine Android 13 / 5.10 outputs with CP1A, CP3A or CP4A 6.1 factory boot/vendor/DLKM images. The historical 5.10 candidate route is not a valid target for those factory baselines.

## Source and workflow review completed

Read from the default branch before code edits:

- Repository README and LICENSE.
- All 308 lines of `NOTES.md`.
- `Readme's/DEVICE_BASELINE.md`, `HALIUM_KERNEL_AUDIT.md` and `PORTING_PLAN.md`.
- All 18 workflow files under `.github/workflows/`.
- `droidian/tangorpro.fragment`.
- `scripts/build-kernel.sh` and `scripts/prepare-halium-initramfs.sh`.
- Both complete generated 5.10 Kconfig snapshots and the GKI build config; the Kconfig snapshots were parsed for duplicate keys and relevant enabled options.
- Historical successful component logs, factory audit logs, the 5.10 kernel build logs and failed candidate packaging logs.

The older `fix/tangorpro-boot-chain` branch is 12 commits behind `main`; the development branch is based on current `main`, not that stale branch.

## Confirmed repository problems to fix

1. `build-all.yml` on `main` orchestrates the Android 13 / 5.10 workflow and does not dispatch the device adaptation build. It is not a current-generation full build.
2. `candidate-images.yml` packages a 5.10 kernel against older factory boot metadata and uses historical artifact IDs. It must be retired or replaced with a build that obtains all inputs from the current run and rejects kernel/module mismatches.
3. Several validation, installer-inspection, adaptation-analysis and release workflows reference fixed historical run IDs, making rebuilds non-reproducible and easy to cross-wire.
4. The successful generic Phosh rootfs, generic Halium initramfs and sparse userdata workflows are separate outputs, not an integrated device image.
5. The generated adaptation package is a skeleton; it does not yet provide a functional TangorPro adaptation.
6. The prior candidate packaging log prints a passing `result=PASS` for initramfs construction but later fails the overall packaging gate. The UFS report uses a hyphenated module filename while one downstream check searches for an underscore-form name. That check should be based on the actual module path and `modules.load`, not a fragile string.
7. A previous candidate's `FLASH.md` contained destructive userdata formatting and partition write instructions despite the candidate not being a validated bootable image. Such instructions must not be promoted to users while the port is unverified.

## Next engineering sequence

1. Verify the current official TangorPro factory package URL/checksum and audit CP4A images, kernel release, partition image sizes, boot headers, bootconfig, AVB metadata, vendor/system DLKM contents and stock module vermagic.
2. Inspect the Google Android 16 6.1 manifest's exact TangorPro build script, module sources and Kleaf prebuilt references. Build on CI and compare the output release/vermagic with the selected factory package. Do not adapt the old 5.10 images to 6.1 firmware.
3. Fix and test the CI orchestration so a run dispatches all required component workflows, uses artifacts from those exact runs, preserves diagnostic logs and fails closed on any version mismatch.
4. Build/validate the Halium-compatible kernel config and initramfs integration for the selected 6.1 branch. Validate early UFS/storage modules before image assembly.
5. Extract current stock vendor/init/firmware/device configuration and generate the real TangorPro adaptation package: fstab, init hooks, module load, udev, firmware and service permissions. Handle panel selection from the actual stock property; do not guess.
6. Integrate graphics/composer/libhybris, touch, Wi-Fi, Bluetooth, audio, charging, sensors, camera, USB, suspend/resume and pogo dock in separate testable milestones.
7. Assemble candidate images only after kernel/stock compatibility, exact boot layout, AVB plan and partition sizes pass. Include hashes and complete stock recovery files in the artifact. Keep flashing instructions out until all those gates pass.
8. Physical-device testing is required for feature status. Collect boot logs, dmesg, service state, input, networking, graphics, audio, camera, power and dock tests before marking anything Working.

## Flash safety

**No flash, erase, format, or slot-change command has been run. No flash commands are authorized by this status report.**

Before any future device write:
- identify the exact installed build/fingerprint and active slot;
- obtain and verify the matching official factory ZIP and its SHA-256;
- verify partition names, sizes, logical/physical classification and fastboot/fastbootd behavior from that same build;
- prepare off-device backups for every partition to be changed;
- prepare and verify the exact stock restore commands and recovery images;
- explain data-loss and bootloader/AVB effects;
- present the exact proposed commands and wait for the user's explicit approval.

## Current blocker

The engineering target must be matched to the tablet's actual installed build. The repo records a prior Android 16 installation, but later audits include Android 17 factory images and the newest discovered December 2026 release is also Android 17. The single most useful device-side fact is the exact Build number / Android version from Settings → About tablet, or `adb shell getprop ro.build.fingerprint`.

Until that baseline is known, build and source audits can proceed, but no image can be declared a compatible flash target.


## Ownership branch update (2026-12-27)

Working branch: `ownership/tangorpro-full-port`, created from the reviewed CP4A development head. This branch is the active engineering line for the current ownership pass.

### New verified CI evidence

- CP4A.261205.008.B2 factory audit run [52157092312](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52157092312) completed successfully. It downloaded the official factory ZIP and verified SHA-256 `0b18094cabd834f3ef9b346425b52f666d608fa03ac7a681f480f7a62d31fc36`. It inspected the split boot images and reported 319 `vendor_dlkm` modules, 59 `system_dlkm` modules and 194 early `vendor_kernel_boot` modules. These are factory-audit results, not proof this is the build installed on the tablet.
- Generic Halium initramfs run [52156627980](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52156627980) completed successfully. It produced a 16,850,218-byte gzip initramfs from Droidian's `linux-initramfs-halium-generic:arm64` package. The image is generic and has not yet had TangorPro early modules integrated.
- CP4A kernel run [52157062424](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52157062424) synced the Google TangorPro manifest and confirmed the manifest's common kernel Makefile was Linux 6.1.124. It failed before compilation at the GKI pin step because the repo-managed `kernel/aosp` checkout has no Git remote named `origin`. The log's exact error was `fatal: 'origin' does not appear to be a git repository`. No kernel build or module ABI result came from this run.
- The kernel workflow was corrected to fetch the exact `android14-6.1.172_r00` tag directly from Google's canonical `https://android.googlesource.com/kernel/common` remote and verify commit `fec170e6409ce49bc009a879fddb47f9a1ad9f01`. The tag-to-commit mapping is published by Google's Android Common Kernel Gitiles page. See <https://android.googlesource.com/kernel/common/%2B/refs/tags/android14-6.1.172_r00>.
- The kernel helper now defaults to the TangorPro Android 16 6.1 manifest branch instead of silently selecting the obsolete Android 13 / 5.10 line.
- The rootfs validator, recovery installer inspector and stock-module comparison had push triggers despite requiring explicit source run IDs. Their push triggers have been removed. The full-build orchestrator now passes the exact rootfs/kernel/factory run IDs to those validation workflows.

### Current engineering status

- **Android 17 CP4A factory metadata:** Validated in CI.
- **Generic Halium initramfs:** Built.
- **TangorPro 6.1.172 kernel/modules:** Not built yet. The earlier job stopped before compilation; the corrected fetch has not yet passed a CI build.
- **Generic Phosh rootfs:** Historical successful generic build exists, but the latest CP4A orchestrator has not completed a fresh rootfs validation in this branch.
- **Device adaptation:** Skeleton only. No real TangorPro init/fstab/udev/firmware integration has passed.
- **Boot-chain image set:** Not assembled for the CP4A build.
- **AVB/vbmeta and partition-size compatibility:** Not validated for a candidate Droidian image.
- **Physical tablet boot:** Not tested.

Feature matrix remains unchanged: display, touch, GPU, Wi-Fi, Bluetooth, audio, charging, sensors, cameras, USB, suspend/resume and dock are all **Untested**. No feature is marked Working or Broken because no target-OS hardware test evidence exists yet.

### Next build gates

1. Run the corrected 6.1.172 kernel job. Diagnose the next failure from its actual logs; do not promote partial dist outputs.
2. Compare source-built boot-critical modules with the CP4A stock module list and ABI evidence. Full vermagic equality is a useful first filter, not a substitute for symbol/KMI checks.
3. Validate the newly orchestrated rootfs ZIP, embedded API33 GSI, recovery install script and sparse userdata image using run IDs from the same orchestration.
4. Integrate verified early UFS/storage modules into Halium initramfs only after confirming the actual CP4A ramdisk formats and module paths.
5. Build a real TangorPro adaptation package from audited CP4A init/VINTF/module configuration; do not use the existing generated skeleton as a functional package.
6. Assemble boot/DTBO/vendor_boot/vendor_kernel_boot/DLKM images only after matching source modules, Android boot headers, AVB behavior and each target partition's exact capacity are verified.
7. Test on the physical tablet only after a safe, build-matched flash/recovery plan exists. No flash, erase, format or slot-changing command has been run.



## Live ownership update (2026-12-27, later CI pass)

### Repository changes since the initial ownership report

- The kernel workflow has been repaired and now validates the Halium fragment against the actual GS201 Kleaf `devices_defconfig_fragments` filegroup, rather than assuming the TangorPro package owns that shared filegroup.
- The GKI fetch now uses Google's canonical `kernel/common` URL and a shallow pinned tag fetch for `android14-6.1.172_r00` (commit `fec170e6409ce49bc009a879fddb47f9a1ad9f01`). The new fetch path has been queued in CI; it has not yet completed the compile.
- The generic early-module integration script now recognizes LZ4, gzip, XZ, Zstandard and raw CPIO ramdisks, checks the Android KMI of every early module, verifies both UFS core and Pixel FIPS modules are listed, regenerates flattened `depmod` metadata and records hashes. This helper has passed shell lint but has not yet completed an integrated initramfs CI run.
- The CP4A-specific Halium initramfs integration workflow has been added. It selects the early ramdisk containing the exact UFS modules from the kernel's `vendor_kernel_boot.img`, then integrates those modules into the generic Halium image.
- The factory audit now extracts symbol CRC tables for UFS core/FIPS, Wi-Fi, touch and Mali from the CP4A stock modules. The kernel workflow collects the corresponding built-module CRCs. A separate workflow compares stock and built vermagic plus selected symbol CRC tables.
- The end-to-end workflow now calls all component workflows as reusable workflows in one parent Actions run. This avoids hard-coded historical run IDs and allows every component to consume artifacts by the same `github.run_id`.
- The full pipeline includes kernel, factory audit, generic initramfs, Phosh rootfs, adaptation skeleton, stock ABI comparison, rootfs/GSI validation, recovery installer inspection, sparse userdata packaging and kernel-matched early-module initramfs integration.

### Latest CI evidence

- Workflow YAML and standalone Bash syntax/ShellCheck validation passed in [run 52159817641](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52159817641).
- The earlier same-run component attempt [52159658450](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52159658450) successfully built and uploaded the Droidian adaptation skeleton artifact and generic Halium initramfs artifact. Its generic rootfs job was later cancelled by a newer run's concurrency lock; the end-to-end pipeline did not pass.
- The first 6.1.172 GKI fetch attempt [52158668474](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52158668474) remained in the GKI fetch step for an unusually long time. It used the non-shallow fetch, so no conclusion about compilation or compatibility can be drawn from it.
- A fresh full build run [52159848144](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52159848144) is now active with the shallow GKI fetch and a separate kernel concurrency lane. At the time of this update, rootfs, generic initramfs, adaptation and kernel jobs have started; the factory audit is queued. No kernel artifact, stock ABI comparison or complete pipeline result is available yet.

### Current evidence-based state

- **Workflow syntax and shell helper checks:** Validated in CI.
- **CP4A factory package and stock module inventory:** Validated in CI by the earlier factory audit.
- **Droidian adaptation skeleton:** Built in CI. It is a skeleton, not a functional TangorPro adaptation.
- **Generic Halium initramfs:** Built in the current parent run. It has not yet been merged with device-specific early modules.
- **Generic Phosh rootfs:** A fresh run is in progress; no artifact from the latest full run is confirmed yet.
- **TangorPro 6.1.172 kernel/modules:** Not built yet. The latest shallow-fetch attempt is in progress.
- **Stock module ABI comparison:** Not run against a fresh successful kernel artifact.
- **Kernel-matched CP4A Halium initramfs:** Workflow added but not validated in CI yet.
- **Device-specific boot-chain package and image:** Not built.
- **AVB/vbmeta, partition capacity, backup/restore plan:** Not validated for a candidate.
- **Physical tablet boot and all feature tests:** Not tested.

The feature matrix remains unchanged: display, touch, GPU, Wi-Fi, Bluetooth, audio, charging, sensors, cameras, USB, suspend/resume and dock are all **Untested**. The successful CI steps above do not establish that any of those features work under Droidian.

### Immediate dependency gates

1. Finish the current shallow-fetch kernel build; capture exact failing logs if it does not pass.
2. Complete the CP4A factory audit and produce the stock module symbol CRC tables.
3. Compare the newly built modules against the exact CP4A stock vermagic and exported symbol CRC tables.
4. Integrate the exact CP4A early UFS/FIPS modules and validate the Halium initramfs.
5. Complete rootfs validation, recovery installer analysis and userdata container checks.
6. Only then design an Android 17 CP4A candidate boot-chain package with exact stock boot headers, partition capacity and AVB handling. This would still be a CP4A reference image until the tablet's installed build is identified and matched.


## Primary-target correction and current Android 16 build (2026-12-27)

The previous ownership notes elevated CP4A.261205.008.B2 (Android 17 / 6.1.172) to the active build target. This has now been corrected: **the primary engineering target is Android 16 CP1A.260505.005 / Linux 6.1.145**, matching the Android 16 installation previously reported for the tablet. CP4A remains a separately labelled secondary target; its kernel/modules and factory blobs must never be mixed with CP1A.

### CP1A factory evidence

- Existing official factory audit [run 49914481785](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/49914481785) completed successfully.
- The official Google factory ZIP was 3,632,164,687 bytes and passed SHA-256 verification against `75e3f7d4bbe3a5e2648ee1f79c0f5d4231021cf0a1bda142724536d1d4713660`.
- Stock kernel release extracted from the CP1A boot image: `6.1.145-android14-11-gfa1d6308d1fe-ab14691759`.
- Factory image sizes from that audit: boot 67,108,864 bytes; init_boot 8,388,608; vendor_boot 67,108,864; vendor_kernel_boot 67,108,864; dtbo 16,777,216; vendor_dlkm 54,554,624; system_dlkm 11,714,560; vbmeta 12,288; vbmeta_system 8,192; vbmeta_vendor 4,096.
- These are **factory image sizes**, not confirmed GPT partition capacities. They are not sufficient by themselves to authorize repacking or flashing.
- Factory audit artifact: `tangorpro-cp1a-260505-005-android16-factory-audit` (existing run artifact ID 17053071372). The artifact includes stock images; they are CI inputs, not to be committed into the repository.

### New CP1A workflows committed

- `.github/workflows/tangorpro-kernel-cp1a.yml`: TangorPro Android16 device tree, Google common kernel GKI tag `android14-6.1.145_r00`, pinned commit `266f523db5be6cf93b3a2c4f58251dfa65768e35`, expected module release prefix `6.1.145-android14-11`. The workflow wires the Halium fragment into the shared GS201 Kleaf defconfig filegroup and gates required early UFS/FIPS, Wi-Fi, touch, GPU and RNDIS modules. It has not yet passed a kernel compile.
- `.github/workflows/factory-android16-audit.yml`: now reusable and expanded to unpack the init_boot ramdisk, record its panel/display configuration, inventory vendor_kernel_boot early modules and export selected stock module symbol CRC tables. Its updated CP1A workflow has not yet completed in the current ownership pipeline.
- `.github/workflows/verify-kernel-against-stock-cp1a.yml`: exact source-built-vs-stock vermagic and selected symbol-CRC checks.
- `.github/workflows/halium-initramfs-cp1a.yml`: selects early UFS/FIPS modules from the CP1A-matched kernel's vendor_kernel_boot and validates their Android KMI before building the integrated initramfs.
- `.github/workflows/build-everything-android16.yml`: one parent Actions run invokes factory audit, kernel, generic initramfs, Phosh rootfs, adaptation skeleton, ABI verification, rootfs validation, installer audit, userdata container and CP1A initramfs integration. The generic Halium artifact has been renamed neutrally so it is not mislabelled CP4A.

### Current CI evidence

- Workflow YAML and standalone Bash lint passed in [run 52160815382](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52160815382).
- Android 16 CP1A parent build [run 52160815571](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52160815571) was created from commit `5c9b895740fe5a9cecfe1b89ba23197f5f170b45`. At the time of this status update, five independent component jobs had started: CP1A factory audit, 6.1.145 kernel, generic Halium initramfs, Phosh rootfs and adaptation skeleton. No artifacts or completed kernel result had yet been confirmed.
- The CP4A Android17 parent workflow was also queued by a shared workflow-file change. It is an alternate build and must not be confused with the CP1A primary pipeline.

### Exact current status

| Component | Status |
|---|---|
| CP1A.260505.005 official factory ZIP hash and baseline | **Validated in CI** (existing run 49914481785) |
| CP1A expanded init_boot/panel and stock module CRC audit | In progress in run 52160815571 |
| Android 16 / 6.1.145 kernel/modules | **Untested** until a successful current CI build and ABI gate |
| Generic Halium initramfs | Previous successful generic build exists; latest CP1A run in progress |
| Generic Phosh/API33 rootfs | Previous successful generic build exists; latest CP1A run in progress |
| Droidian adaptation package | Skeleton only; not functional device adaptation |
| Stock vermagic and symbol CRC comparison | Not yet passed for CP1A |
| CP1A early UFS/FIPS-integrated Halium initramfs | Workflow added; not yet built/validated |
| Device-specific init/fstab/udev/firmware/service configuration | Not implemented/validated as a complete adaptation |
| Boot-chain image set, AVB/vbmeta and GPT capacity checks | Not built/validated |
| Physical tablet boot | Not tested |

Feature matrix: display, touch, GPU, Wi-Fi, Bluetooth, audio, charging, sensors, cameras, USB, suspend/resume and dock remain **Untested**. No feature is marked Working or Broken because there is no Droidian-on-device evidence.

### Next engineering gates

1. Finish run 52160815571. Diagnose failures from exact step logs before changing source.
2. Pass the CP1A 6.1.145 build and selected stock vermagic/CRC compatibility gate.
3. Pass expanded CP1A factory audit and CP1A early-module initramfs integration.
4. Finish Phosh rootfs/GSI validation, recovery installer audit and sparse userdata round-trip.
5. Implement a real device adaptation package from CP1A's extracted vendor init, VINTF, module-load configuration, panel property, HAL list, permissions, firmware and userspace dependencies. Verify each source before adding it.
6. Build a partition-image packager only after the exact image formats, stock boot headers, per-partition capacities, AVB/vbmeta dependencies and rollback semantics are established.
7. Request physical tablet tests only after a candidate image is coherent and accompanied by an exact matching factory backup/restore plan.

The Android build installed on the physical tablet remains unconfirmed. The CP1A reference is the right primary engineering branch given the previously reported Android 16 installation, but it must not be labelled a flash target until the actual `ro.build.fingerprint`, active slot and factory package on the tablet are checked.


## CP1A vendor API / rootfs compatibility assessment (2026-12-27)

The question of whether the existing API33 Phosh rootfs is mismatched to Android16 was investigated against the official CP1A vendor properties and AOSP's current vendor API calculation. The earlier suspicion that Android16 SDK36 automatically required a matching API36 rootfs was incorrect.

The CP1A vendor build.prop contains:
- `ro.product.first_api_level=33`
- `ro.board.api_level=202504`
- `ro.board.api_frozen=true`
- `ro.vendor.build.version.sdk=36`

AOSP documents that `ro.vndk.version` is deprecated after Android 14 QPR3 and that newer systems use vendor API properties. Its Android16 vendor API implementation converts SDK API levels below 35 to the same numeric vendor API. Thus first API 33 converts to vendor API 33; with a frozen board API of 202504, the formula yields `min(202504, 33)=33`. The repo's API33 rootfs is therefore the correct **source-backed rootfs API candidate** for this frozen vendor interface, despite the active Android16 framework. See:
- AOSP vendor API calculation: <https://source.android.com/docs/core/architecture/api-flags>
- Android16 conversion implementation: <https://android.googlesource.com/platform/system/core/+/android16-qpr2-release/libvendorsupport/version_props.cpp>
- Droidian's legacy API-rootfs selection rule: <https://github.com/droidian/porting-guide/discussions/31>

This is not a runtime compatibility test. Confirm `getprop ro.vendor.api_level` on the physical device and still validate the exact Halium/GSI image on this kernel. Do not change the rootfs to API36 based only on the Android framework SDK level.

The stock display script checks `ro.boot.primary_panel_drv`. Inspection of the extracted CP1A init_boot ramdisk did not find that property value there. The stock script's explicit fallback is `panel-samsung-emul`. This fallback is source evidence only; the actual boot-time property, panel selection and working display under Droidian remain untested.

The new stock-reference audit script records the AOSP-derived vendor API and the stock panel fallback without inventing a runtime panel value.


## Engineering checkpoint: CP1A audit corrections identified

A source review against the unpacked CP1A factory tree identified two pending corrections before the current component build can be accepted:

1. The CP1A kernel workflow still contains a stale post-build release assertion for `6.1.172`. The CP1A build must assert `6.1.145-android14-11` instead. Until corrected and rerun, a successful compile could still be rejected at the artifact-audit step.
2. The stock-reference audit must distinguish vendor `modules.load` from TangorPro-specific modules loaded by `init.insmod.tangorpro.cfg`. The Wi-Fi/touch modules must be checked in the device-specific config and filesystem inventory, not assumed to all appear in vendor `modules.load`.

These are source-level issues found during review; no successful CP1A kernel artifact or full stock ABI result is claimed from them. The fixes and a clean rerun are still required.

The generic initramfs integration remains unvalidated against the actual CP1A flat early module tree. CP1A's early storage module names are `fips140.ko`, `ufs-exynos-gs.ko` and `ufs-pixel-fips140.ko`; this is the required CP1A-specific module set.

All physical hardware features remain Untested. No flash/erase/format operation has been run.
