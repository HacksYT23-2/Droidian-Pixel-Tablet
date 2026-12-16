# TangorPro Droidian port notes

Last updated: 2026-12-16

## Goal and guardrails

Build flashable Droidian (Phosh) artifacts for Google Pixel Tablet `tangorpro` (Tensor G2 / GS201, arm64, 8 GB RAM) using GitHub Actions only. Stay on the Halium/Droidian route. No binaries in git. Do not create placeholder images or claim boot success without device evidence.

User says the tablet currently runs Android 16 with an unlocked bootloader. The chosen porting stack is Halium 13, a Halium 13 GSI, and Droidian Phosh. Do not downgrade firmware or bootloader. Never write to the tablet unless the user has reviewed the exact command, impact, and recovery plan and then explicitly approves.

## Critical version compatibility finding

The factory package requested by the user is `CP3A.261005.002.A1`, filename `tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip`.

Google's official factory-image page lists this build as **Android 17.0.0**, not Android 16. Google publishes SHA-256:

`09b4f2ca8cbfe6f82eb5f07b3d87b2f532829ea68ee877fdd7ca4364e7b07df2`

Official download URL:
`https://dl.google.com/dl/android/aosp/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip`

The exact official kernel manifest branch for Android 13 / Linux 5.10 is confirmed to exist:
`android-gs-tangorpro-5.10-android13-qpr3`.

Google's manifest for that branch includes the TangorPro device build script and the matching module source projects. The manifest includes kernel/common, kernel/gs, kernel/devices/google/tangorpro, and Google module sources for AOC/AOC IPC, display, GPU, GXP GS201, touch drivers, WLAN (BCMDHD 4389), and other device modules. The exact manifest's device build entrypoint is exposed as the top-level `build_tangorpro.sh` linkfile.

Google's current manifest also lists a separate `android-gs-tangorpro-6.1-android16` branch. Do not combine 5.10 Android 13 modules with 6.1 Android 16/17 modules.

**Compatibility gate:** the requested Android 13 / 5.10 kernel + Halium 13 stack and the CP3A Android 17 factory stack are different generations. We must inspect the exact factory boot/vendor images and module sets before deciding whether a bootable combination exists. The 5.10 kernel may be compiled as a candidate, but do not package it with Android 16/17 vendor modules or label that mixture flashable. If the actual installed firmware is Android 16, its exact build ID and factory package need to be identified independently. Do not recommend or perform a firmware downgrade.

## Official research and references

- Google factory images: https://developers.google.com/android/images
- Google kernel manifest refs: https://android.googlesource.com/kernel/manifest/+refs
- Exact Android 13 TangorPro manifest: https://android.googlesource.com/kernel/manifest/+/refs/heads/android-gs-tangorpro-5.10-android13-qpr3/default.xml
- Droidian kernel compilation: https://github.com/droidian/porting-guide/blob/master/kernel-compilation.md
- Droidian porting overview: https://docs.droidian.org/docs/porting/
- Halium first steps: https://docs.halium.org/en/latest/porting/first-steps.html
- Droidian rootfs builder: https://github.com/droidian-images/droidian
- Droidian rootfs templates: https://github.com/droidian-releng/rootfs-templates
- Official Droidian Android API 33 GSI binary package: https://github.com/droidian/android-system-gsi-33-bin

Droidian's official GSI rootfs recipe installs `android-system-gsi-33:arm64` and the API 33 Hybris adaptation package. This is the official route for including the Halium Android 13 GSI userspace component in the Phosh rootfs, rather than inventing a third-party GSI URL.

## Repository findings at this resume

- Read the existing repository tree and `NOTES.md`.
- The repo already contains the Halium config fragment `droidian/tangorpro.fragment` enabling:
  - `CONFIG_CGROUP_DEVICE=y`
  - `CONFIG_CGROUP_PIDS=y`
  - `CONFIG_PID_NS=y`
  - `CONFIG_USER_NS=y`
- `configs/tangorpro-device.config` is an old full 5.10.157 config snapshot, not yet proven to be the exact current stock TangorPro config.
- `configs/tangorpro-gki-build.config` and `GKI_DEFCONFIG_FRAGMENT` still need verification against the actual Android 13 build script; do not assume the fragment is applied just because it exists.
- Previous Android 16/6.1 workflow was wrong for the user's newly clarified 5.10/Android 13 kernel target. It has been replaced on main with the 5.10 Android 13 manifest workflow.
- No image has been flashed or written to a device.

## Workflows and run results

### Factory image audit

Workflow: `.github/workflows/factory-audit.yml`

Run #1: `49766141451` (in progress at last poll).
It downloads the official Google factory ZIP, verifies the published SHA-256, inventories outer/inner ZIP contents, extracts available stock boot-related images, inspects Android boot/vendor_boot headers, unpacks them with AOSP mkbootimg tooling, and uploads the audit plus stock boot components as a GitHub Actions artifact.

Expected official factory checksum is recorded above. Actual download, checksum result, image list, header versions, and kernel release are **not yet confirmed** until the workflow completes and its report is inspected.

### Kernel build

Workflow: `.github/workflows/tangorpro-build.yml`

Main has been changed to sync:
`android-gs-tangorpro-5.10-android13-qpr3`

The workflow:
- Installs Android kernel build dependencies.
- Caches `kernel/.repo` and `kernel/out`.
- Syncs the exact manifest and saves a pinned manifest.
- Verifies the TangorPro build entrypoint and Google module source tree.
- Invokes the manifest-provided `build_tangorpro.sh`.
- Audits final Kconfig options and inventories outputs.
- Uploads kernel/module dist outputs and diagnostics.

Run #8 (`49764786781`) synced the Android 13 branch and passed source-layout validation; the build step was in progress at last poll.
Run #10 (`49765257555`) was also syncing the same branch at last poll.
The latest main workflow fix is commit `181fda95c4b275d5e5302720e6c1cc3ad7ff0836`; its run is expected to start from the corrected Android 13 workflow.

The obsolete Android 16 run #12 (`49765305343`) failed during Bazel analysis because Google's internal FIPS prebuilt URL returned HTTP 404 for `fips140.ko`. It was not a kernel compile failure, and it is not the selected build target. Do not retry that 6.1 workflow.

### Droidian Phosh rootfs

Workflow: `.github/workflows/rootfs-build.yml`

Run #1 (`49765490965`) failed at the Phosh package installation stage. The actual dependency error was:
`gnome-control-center -> libaccountsservice0 (>= 23.13.9)`, but no matching package was available.

Root cause established from Debian package metadata:
- Debian Bookworm provides accountsservice 22.08.8, too old.
- Debian Trixie provides libaccountsservice0 23.13.9-7, which satisfies the declared dependency.

The workflow has been corrected to patch the checked-out official rootfs template suite from Bookworm to Trixie before building, and to mount the host `out/` directory at the builder's expected `/buildd/out` path. It now creates SHA256SUMS for the output.
Run #2 (`49765761476`) is the old unpatched attempt and was still running at last poll.
Run #3 (`49766233426`) is queued with the Trixie fix. Inspect its full logs if it fails; fix the first real dependency error rather than hiding it.

## Plan from here

1. **Complete factory audit**
   - Confirm the download URL and checksum verification succeeded.
   - Record exact outer and inner archive names, all image names and byte sizes.
   - Record boot header versions, kernel image extraction, embedded kernel release, vendor_boot header and AVB markers.
   - If the package contains `super.img`, inspect its logical partition metadata and extract matching `vendor_dlkm` / `system_dlkm` modules using Android LP tooling.
   - Preserve the stock boot images as workflow artifacts, not git files.

2. **Complete Android 13 / 5.10 source build**
   - Inspect the actual `build_tangorpro.sh`, device build config, defconfig, and module source manifest from the synced tree.
   - Verify how the build consumes Halium config options. Do not assume `GKI_DEFCONFIG_FRAGMENT` is honored without evidence.
   - Build kernel and every module from the same 5.10 manifest branch.
   - Verify the built `.config`, module vermagic, module outputs, DTBs and dist artifacts.
   - Fix errors from logs and retry.

3. **Resolve Android 16/17 compatibility early**
   - Compare actual factory kernel release, boot header versions, vendor_boot layout, vendor_dlkm/system_dlkm module versions and partition layout against the built 5.10 outputs.
   - If the 5.10 kernel cannot match the installed firmware/vendor stack, document the concrete blocker. Do not force an incompatible mixture.
   - Do not change the tablet's firmware or bootloader.

4. **Build Droidian Phosh rootfs**
   - Use official Droidian builder and API 33 GSI package.
   - Verify rootfs artifact type, architecture, size and checksums.
   - Build a TangorPro adaptation package only from inspected hardware configuration, init, udev, fstab, firmware and vendor data.

5. **Offline boot packaging**
   - Build/patch only the images supported by the exact boot chain.
   - Keep kernel, modules, DTB/DTBO, vendor_boot ramdisks and vendor_dlkm/system_dlkm from one compatible kernel generation.
   - Validate boot headers, AVB metadata, image sizes and partition fit.
   - Do not create fake or unverified `vendor_kernel_boot`, `vendor_dlkm`, or `system_dlkm` images.

6. **Artifacts and final guide**
   - Publish only validated images, rootfs, checksums, manifest and build report as workflow artifacts.
   - Write `FLASH.md` only after the exact partition layout and image compatibility are proven.
   - Include a backup and recovery path for every partition to be changed.
   - Stop before any flash/erase/slot-write command and wait for explicit approval.

## External access constraints

The GitHub runner can download public Google factory packages and source. The connector cannot directly see the user's local `~/Downloads` folder or the physical tablet. The factory audit workflow downloads the exact public CP3A package independently.

If the user's actually installed Android 16 build differs from CP3A, a phone-only check can identify it:
1. Open Settings.
2. Tap About tablet.
3. Tap Android version.
4. Read the Build number and Android version.

No such action is needed yet while the public factory audit continues. If exact installed build confirmation becomes necessary, ask for those two values only.

No tablet partition has been written.
