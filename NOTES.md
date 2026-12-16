# TangorPro Droidian port notes

Last updated: 2026-12-16

## Goal
Port Droidian (Debian + Phosh) to Google Pixel Tablet tangorpro (Tensor G2 / GS201, 8 GB RAM). First boot target: display, touch, Wi-Fi, SSH over USB networking. Stay on Halium/Droidian, using the user's Halium 13 GSI base and generic Phosh rootfs.

## User-provided setup
- Tablet is reported to run Android 16; bootloader is reported unlocked.
- Factory package: `~/Downloads/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca/tangorpro-cp3a.261005.002.a1`.
- Halium 13 GSI and generic Phosh rootfs are stated to be available locally.
- This GitHub connector cannot see the user's local Downloads directory. No factory image has been inspected in this session. Never infer image contents from the path.

**Version discrepancy:** current public factory catalog data labels `CP3A.261005.002.A1` as Android 17, while the user reports Android 16. Verify `ro.build.version.release`, `ro.build.id`, and the kernel release extracted from the actual `boot.img` before choosing vendor artifacts. Do not mix artifacts across releases.

## Repository findings
- `NOTES.md` was missing at the start of this session.
- The prior workflow targeted Android 13 / Linux 5.10 and is obsolete for the current Android 16 target.
- Previous device baseline and kernel audit describe an older factory package. They must not be treated as facts about the current package.
- Existing `droidian/tangorpro.fragment` enables `CONFIG_CGROUP_DEVICE`, `CONFIG_CGROUP_PIDS`, `CONFIG_PID_NS`, and `CONFIG_USER_NS`; these options still need verification in the actual built kernel config.

## Research
- Google's Pixel kernel guide maps Pixel Tablet to `android-gs-tangorpro-6.1-android16` with GKI `android14-6.1`.
- The Android 16 TangorPro kernel uses Kleaf/Bazel and the top-level `build_tangorpro.sh` entrypoint.
- Pixel Tablet kernel artifacts use split partitions including `boot`, `dtbo`, `vendor_kernel_boot`, `vendor_dlkm`, and `system_dlkm`. Matching stock DTB/DTBO and vendor modules must be preserved.
- Droidian runs on Halium. Kernel compilation alone is not a Droidian image; device adaptation, Halium integration, rootfs, boot integration and hardware validation remain.

## Work completed 2026-12-16
1. Read the repository tree and existing README, device baseline, kernel audit, porting plan, workflow, kernel wrapper and config fragment.
2. Identified that the old Android 13 / 5.10 build branch does not match the stated Android 16 target.
3. Changed `scripts/build-kernel.sh` to call the Android 16 TangorPro Kleaf entrypoint.
4. Changed GitHub Actions to sync `android-gs-tangorpro-6.1-android16`, verify the TangorPro build files and Halium config fragment, build and upload `out/tangorpro/dist`.
5. Updated repository baseline, audit and porting plan to distinguish historical Android 13 findings from the active target.

## Plan
1. **Kernel:** sync and build the exact TangorPro 6.1 branch; inspect the actual `.config`, kernel, DTBs, modules and dist artifacts. If Halium options are not enabled, correct the appropriate Kleaf configuration and rebuild.
2. **Factory audit:** inspect the exact factory package; record Android release/build ID, kernel version, boot header, partitions, AVB state, DTB/DTBO, vendor ramdisks, modules and firmware.
3. **Halium 13 adaptation:** inspect the GSI and Phosh rootfs; establish Android vendor interface compatibility; create TangorPro adaptation, init scripts, fstab, udev rules, properties, permissions, firmware links and module loading from inspected source files.
4. **Offline assembly:** integrate kernel/initramfs with matching stock DTB/DTBO and vendor boot components, Halium GSI and Phosh rootfs. Validate headers, sizes and partition fit without writing to the tablet.
5. **Bring-up:** reach shell and SSH over USB first, then validate display, touch and Wi-Fi. Diagnose logs and update this file after each attempt.
6. **Safety:** stop before `fastboot flash`, `fastboot erase`, slot changes or any other device write. Before such a step, present the exact command, effects and recovery procedure and wait for explicit approval.

## Exact inputs needed when blocked
The local factory package is not accessible through the GitHub connector. To inspect it, upload or otherwise expose these files: `boot.img`, `init_boot.img`, `vendor_boot.img`, `vendor_kernel_boot.img`, `dtbo.img`, `vbmeta.img` and related vbmeta images if present, plus `flash-all.sh` or `fastboot-info.txt` and package metadata.

Before rootfs integration, the Halium 13 GSI build identifier/image and generic Phosh rootfs archive or exact build recipe must also be accessible.

No tablet partition has been written.
