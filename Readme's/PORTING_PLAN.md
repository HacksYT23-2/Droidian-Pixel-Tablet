# Droidian / Phosh on Pixel Tablet (TangorPro)

## Goal

Build a flashable Droidian (Phosh) port for Google Pixel Tablet `tangorpro` (Tensor G2 / GS201, 8 GB RAM, arm64) using GitHub Actions only.

Required first-boot targets:
1. Shell access and SSH over USB networking
2. Display
3. Touch
4. Wi-Fi

Porting route: Halium 13 + official Android API 33 Halium GSI integration + Droidian Phosh rootfs. Do not switch to Mobian or mainline Linux.

## User-provided state

- Tablet currently reported as Android 16.
- Bootloader reported unlocked.
- Factory reference: `CP3A.261005.002.A1`.
- Kernel target: Google's Android 13 TangorPro 5.10 source.
- Halium 13 base and generic Phosh rootfs are the selected stack.

## Confirmed version mismatch

Google's official factory page identifies `CP3A.261005.002.A1` (October 2026) as Android 17.0.0, not Android 16. Official factory ZIP:
https://dl.google.com/dl/android/aosp/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca.zip

Google-published SHA-256:
`09b4f2ca8cbfe6f82eb5f07b3d87b2f532829ea68ee877fdd7ca4364e7b07df2`

The exact Android 13 kernel branch exists:
`android-gs-tangorpro-5.10-android13-qpr3`.

Google also lists `android-gs-tangorpro-6.1-android16`. Do not combine 5.10 modules with 6.1 vendor modules. If the tablet is actually on Android 16/17 and its matching vendor/boot stack requires 6.1, stop the 5.10 packaging path and document the incompatibility. Do not downgrade firmware or bootloader.

## Work sequence

### 1. Factory image audit
- Download the official Google factory ZIP in Actions.
- Verify the published SHA-256 before extraction.
- Inventory every partition image and byte size.
- Inspect boot and vendor_boot headers, DTB/DTBO, AVB metadata, kernel release, dynamic partition metadata and vendor/system modules.
- Preserve relevant stock images as workflow artifacts.

### 2. Kernel and modules
- Sync the exact Google Android 13 TangorPro 5.10 manifest branch.
- Use the manifest-provided TangorPro build entrypoint.
- Build the kernel and all matching Google module source projects from that same branch.
- Apply the Halium config fragment using the actual build system's supported mechanism.
- Verify final .config, kernel release, module vermagic, DTBs and dist outputs.
- Cache repo downloads/compiler outputs and retain diagnostics.

### 3. Early compatibility decision
- Compare built 5.10 kernel/modules with the exact factory image's kernel and vendor modules.
- Check boot header, vendor_boot layout, DTB/DTBO and partition fit.
- Do not package a mixed-generation image. If 5.10 cannot run with the installed Android 16/17 vendor stack, record the evidence and identify the viable next branch without asking the user to downgrade.

### 4. Official Droidian userspace
- Use Droidian's official rootfs builder and Phosh recipe.
- Include the official API 33 Android GSI package `android-system-gsi-33:arm64` and `adaptation-hybris-api33`.
- Verify rootfs type, architecture, image size and SHA256SUMS.
- Rootfs build currently uses Debian Trixie because current Droidian Phosh packages require `libaccountsservice0 >= 23.13.9`, which is not available in Bookworm.

### 5. TangorPro device adaptation and image packaging
- Derive init scripts, fstab, udev, properties, permissions, firmware links, modules and display/touch/Wi-Fi configuration from the verified factory image and device source.
- Assemble only compatible boot-related images.
- Check boot, init_boot, vendor_boot, vendor_kernel_boot, dtbo, vbmeta, vendor_dlkm and system_dlkm as applicable to the actual factory partition layout.
- Validate image formats, headers, AVB state, partition sizes and SHA256 sums.

### 6. First boot and safety
- Do not write to the tablet until the exact partition write commands and recovery path are reviewed and approved by the user.
- Before any flash/erase/slot operation, show the exact command, explain effects and recovery, then wait.
- After a separately approved boot, validate SSH/USB networking, display, touch and Wi-Fi.

## Deliverables

- Verified kernel and matching module artifacts
- Droidian Phosh rootfs and official Halium GSI package integration
- Only compatible boot-related images
- SHA256SUMS and build reports
- `FLASH.md` containing exact flashing order, backup commands and recovery procedure for every changed partition

No device partition has been written.
