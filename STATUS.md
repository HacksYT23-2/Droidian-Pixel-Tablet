# TangorPro Droidian Port: Live Status

Last reviewed: 2026-12-27
Working branch: `bringup/tangorpro-android17-port`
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

A December 2, 2026 Google Pixel Community update lists CP4A.261205.008.B2 for Pixel Tablet. Third-party factory-image indexes report the filename `tangorpro-cp4a.261205.008.b2-factory-0b18094c.zip`, SHA-256 `0b18094cabd834f3ef9b346425b52f666d608fa03ac7a681f480f7a62d31fc36`, and a kernel release of `6.1.172-android14-11-g685790ab5382-ab16614533`.

That CP4A factory ZIP and its checksum have **not** yet been independently downloaded and validated by this repository's CI. Treat these details as a research lead until the official download and SHA-256 are verified.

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


## Development work added on `bringup/tangorpro-android17-port` (2026-12-27)

The following changes are committed on this separate branch. **All new workflows are unrun.** The GitHub connection used during this work can inspect and edit repository content and read Actions runs/logs/artifacts, but it does not expose a workflow-dispatch operation. Earlier branch push runs appeared as completed failures with zero jobs and no artifacts. Therefore no compiler output can be claimed from this session.

### New build and validation workflows

- `.github/workflows/factory-cp4a-audit.yml`: downloads the candidate CP4A.261205.008.B2 factory archive, checks the expected SHA-256, inspects boot headers and stock module sets, extracts text metadata from vendor/DLKM partitions, and unpacks the vendor_kernel_boot ramdisk to record early-module vermagics. It intentionally uploads text audit output rather than stock proprietary partition binaries. The third-party factory archive URL/hash are not considered verified until this workflow passes.
- `.github/workflows/tangorpro-kernel-cp4a.yml`: syncs TangorPro device/module sources, pins `kernel/aosp` to `android14-6.1.172_r00`, builds, and gates output on 6.1.172 KMI prefix, Halium config, required UFS/FIPS modules, and module vermagic inventory. The pinned GKI tree differs from the factory kernel's source revision suffix; prefix-only success is not sufficient proof of ABI compatibility.
- `.github/workflows/verify-kernel-against-stock.yml`: downloads kernel and factory audit artifacts from explicit run IDs and requires exact full `vermagic` equality for UFS core/FIPS, Wi-Fi, touch and Mali drivers. This is a hard gate, not an assurance that every vendor symbol/driver integration is correct.
- `.github/workflows/halium-initramfs-generic.yml`: independently builds the official generic Halium ARM64 initramfs without pinning an obsolete 5.10 kernel artifact.
- `.github/workflows/halium-initramfs-cp4a.yml`: selects the built kernel's own vendor_kernel_boot fragment containing UFS core and FIPS modules, injects those modules into the generic initramfs, and records a KMI check.
- `.github/workflows/build-everything-cp4a.yml`: dispatches the CP4A factory audit, 6.1.172 kernel build, generic initramfs, Phosh rootfs and adaptation skeleton; waits for each; performs the stock module ABI gate; then builds the early-module initramfs and sparse userdata container from fresh run IDs.
- `.github/workflows/lint-port-ci.yml`: uses pinned actionlint v1.7.12 and Bash syntax checks on pull requests and branch pushes.

### Safety corrections

- Retired the legacy `build-all.yml`, `candidate-images.yml`, `publish-candidate-release.yml`, `halium-initramfs-build.yml`, `tangorpro-build.yml` and `validate-kernel.yml` paths that built or packaged Android 13 / 5.10 artifacts against newer firmware.
- Removed the fixed historical rootfs run ID from the userdata-image workflow.
- Changed rootfs validation and installer inspection to require an explicit successful rootfs run ID.
- Updated the README so it no longer implies that a bootable image already exists.
- Updated `scripts/prepare-halium-initramfs.sh` to reject early modules whose Android KMI does not match the selected kernel KMI and to preserve a module vermagic report beside the generated initramfs.

### Current status after these changes

| Component | Status | Evidence |
|---|---|---|
| CP4A factory metadata audit workflow | Committed, unrun | Archive checksum, split boot images, DLKM and vendor ramdisk checks are scripted. No CI result yet. |
| TangorPro 6.1.172 kernel build | Committed, unrun | Build workflow is pinned to the Android Common Kernel release tag; no compiler run/log yet. |
| Exact selected-module ABI comparison | Committed, unrun | Comparator is scripted; no matched artifact pair exists yet. |
| Generic Halium initramfs build | Committed, unrun | Official package extraction workflow exists; no new artifact yet. |
| Early UFS/FIPS initramfs integration | Committed, unrun | Script now validates KMI; workflow has no execution result yet. |
| Generic Phosh rootfs | Previously built | Historical success only; not rebuilt in this development branch. |
| Adaptation package | Skeleton only | Existing official template generator does not configure the physical device. |
| Complete boot image set | Not built | No safe assembler exists yet. |
| Physical boot and hardware tests | Not tested | No device logs or test results have been supplied. |

### Known remaining technical work

1. Run the CP4A factory audit and establish the actual stock partition image names/sizes, header fields, early module set, vendor init configuration, panel-selection property, firmware references and exact per-module vermagics.
2. Run the 6.1.172 kernel build. If the public device/module source fails to build against the pinned 6.1.172 common kernel, diagnose its source/KMI dependencies instead of weakening the checks.
3. Require the exact module ABI comparator to pass. If the stock and rebuilt modules differ, pin or patch the correct Google source revision and repeat.
4. Inspect the CP4A vendor init scripts, VINTF manifests, permissions, hardware services and module load configuration. Build a functional adaptation package from those exact inputs, not from the template skeleton.
5. Add driver/userspace integration milestones for display/composer/Mali, touch, Wi-Fi, Bluetooth, audio, charging/power, sensors, camera, USB gadget/host, suspend/resume and pogo dock. Each needs static source/config checks and later physical tests.
6. Build a real boot chain only after confirming boot image contents, bootconfig, ramdisk fragments, DTB/DTBO selection, exact partition size ceilings and AVB/vbmeta behavior against the selected installed build.
7. Build a full stock rollback artifact set from the matching official factory archive, with checksums and backup/restore procedure. Do not publish a flash script before the matching installed build and partition layout are confirmed.
8. After a separately approved first boot, gather serial/ADB/dmesg logs and test every target feature. Feature states must remain Untested until those logs or user test results exist.

### Workflow execution limitation

A pull request has to put the new `workflow_dispatch` files onto the repository's default branch before GitHub permits manual dispatch of those workflows. The current GitHub tool connection does not provide the workflow-dispatch endpoint. The branch includes a pull-request linter so its workflow YAML and shell scripts can be checked by Actions once the PR is opened. No PR merge, flash, erase, format or slot change has been performed.


## Latest workflow hardening (2026-12-27)

The CP4A factory audit, kernel build, and stock ABI comparator were rewritten as complete files after a repository readback exposed malformed text from earlier incremental edits. Their current content has been re-read from GitHub. The kernel workflow now:
- patches the actual TangorPro Kleaf `defconfig_fragments` filegroup, adding the Halium fragment after the stock TangorPro defconfig;
- pins the common kernel source to `android14-6.1.172_r00` and checks the resolved commit and Makefile version;
- builds the Google TangorPro dist target, requires the declared TangorPro `kernel_images` outputs, and validates the final `.config`;
- records full module vermagic and imported symbol CRC tables for UFS, FIPS, Wi-Fi, touch and Mali modules.

The CP4A factory audit now:
- verifies the candidate factory ZIP SHA-256 before extraction;
- checks the Android boot v4 and vendor boot v4 split images, stock kernel release and panel-selection clues in the init_boot ramdisk;
- inventories modules from vendor_dlkm, system_dlkm and vendor_kernel_boot early ramdisk fragments;
- captures stock module vermagic and imported symbol CRC tables without uploading Google stock partition or module binaries.

The ABI gate requires both exact full vermagic and exact imported-symbol CRC table matches for the six boot-critical modules. The orchestrator's child-run discovery query was also corrected to use jq arguments instead of fragile shell quote escaping.

**Validation state remains UNRUN:** the GitHub connection can edit the repo and read Actions, but does not expose the workflow-dispatch operation. Previous integration-created push runs terminated immediately with no jobs and no artifacts. The new workflows have not yet compiled, linted or executed. A draft pull request is the next route to trigger the repository's pinned actionlint/Bash syntax workflow.

The kernel workflow is still a source/KMI experiment. It does not create the final bootable Android partition set or the device adaptation package. The final image assembler, AVB/partition-size gate, vendor firmware integration and physical hardware verification remain outstanding. All hardware features remain **Untested**. No flash, erase, format or slot-change command has been run.


## First real CP4A CI execution results (2026-12-27)

### Factory baseline

**Validated in CI:** [CP4A factory audit run 52158362765](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52158362765), job `161285209270`, completed successfully.

- The candidate factory archive downloaded and matched the expected SHA-256.
- The workflow extracted and inspected the split boot images, stock kernel release, vendor/system DLKM modules, early vendor ramdisk modules, and vendor init/VINTF metadata.
- The text-only audit artifact was uploaded as `tangorpro-cp4a-261205-008-b2-factory-audit`, artifact ID `17995722362`, size 65,546,369 bytes.
- Artifact ZIP digest: `650668a6b9d4bdd990a4989ebb5dac05f8f81e262d9f158d25720b03e045b7ea`.

This proves the factory audit workflow ran and its checks passed. It does not prove that CP4A is the build currently installed on the user's tablet.

### First kernel source-build attempt

**Failed before compilation:** [kernel run 52158482806](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52158482806), job `161285596135`.

- Checkout, dependencies, repo launcher installation and TangorPro source synchronization completed.
- The build stopped when attempting to fetch `android14-6.1.172_r00` from a remote named `origin`.
- The repo-synced `kernel/aosp` project has no `origin` remote alias, so Git returned `fatal: 'origin' does not appear to be a git repository`.
- No kernel compilation occurred and no kernel artifact was emitted.

The workflow has since been corrected to fetch the tag from the explicit public Google URL `https://android.googlesource.com/kernel/common`. This fix is committed at `d6851609c852c4d0878c9d30113d6c41f690e9a8` and should trigger a fresh kernel run on push. The result of that rerun is pending.

### Lint feedback and correction

The first linter run [52158628868](https://github.com/HacksYT23-2/Droidian-Pixel-Tablet/actions/runs/52158628868) failed because it applied ShellCheck to every legacy workflow, surfaced pre-existing warnings in old audit/rootfs workflows, and found an indentation error in the then-current kernel workflow. The kernel workflow indentation has been corrected. The linter now performs syntax/expression checks across all workflow files with embedded-script linters disabled for the legacy sweep, followed by strict lint on the new CP4A workflows only. It has not yet rerun after these corrections.

The CP4A factory audit and kernel workflows are no longer theoretical-only: they have had actual GitHub runner jobs. The factory audit passed; the first kernel attempt stopped at source-fetch setup, and the explicit-URL fetch fix is awaiting a new run. All physical hardware features remain Untested.
