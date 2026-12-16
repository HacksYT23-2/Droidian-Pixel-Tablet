# Droidian/Phosh on Pixel Tablet (TangorPro)

## Goal

Produce a booting Droidian system with Phosh for the Google Pixel Tablet (tangorpro, Tensor G2/GS201, 8 GB RAM), using the user's chosen Halium 13 approach.

Initial acceptance targets: shell access, SSH over USB networking, display, touch, and Wi-Fi. Audio, sensors, camera, dock and suspend are later targets.

## User-provided setup

- Tablet reports Android 16 and an unlocked bootloader.
- Factory package directory: `~/Downloads/tangorpro-cp3a.261005.002.a1-factory-09b4f2ca/tangorpro-cp3a.261005.002.a1`.
- Base: Halium 13 GSI.
- Userspace: generic Phosh rootfs.
- Stay on Halium/Droidian. Do not switch to Mobian/mainline Linux.

The local Downloads directory is not visible to this GitHub connector. Its image files must be made available before boot packaging can be performed.

## Version and compatibility gate

The previous repository targeted Android 13 / Linux 5.10. That is not the active target and must not be mixed with current factory vendor artifacts.

Google's official kernel documentation maps Pixel Tablet to `android-gs-tangorpro-6.1-android16` with GKI `android14-6.1`. The factory package identifier `CP3A.261005.002.A1` is publicly listed as Android 17 by current factory catalog sources, which conflicts with the user's Android 16 description. Confirm the actual installed release and kernel version from the supplied images before choosing final firmware/kernel pairing.

## Work plan

### 1. Kernel source/build
- Sync Google TangorPro 6.1 Android 16 kernel branch.
- Build via Kleaf/Bazel using `build_tangorpro.sh`.
- Integrate and verify Halium 13 kernel configuration.
- Inspect built kernel, DTBs, modules and boot artifacts.

### 2. Factory package audit
- Unpack the exact matching factory package.
- Record boot header, kernel release, DTB/DTBO, vendor ramdisks, module sets, partition layout/sizes, AVB and firmware.
- Preserve stock images; do not alter the tablet.

### 3. Halium/Droidian device adaptation
- Inspect the Halium 13 GSI and generic Phosh rootfs.
- Validate Android vendor interface compatibility with the selected kernel/vendor files.
- Create TangorPro adaptation package and hardware configuration based on inspected device files.
- Integrate init, fstab, udev, properties, permissions, firmware and module loading.

### 4. Offline image assembly
- Integrate correct kernel/initramfs, stock-matched DTB/DTBO, vendor boot components, Halium GSI and Phosh rootfs.
- Validate image format, headers, sizes and partition fit.
- Produce reversible test artifacts without writing to the device.

### 5. First boot and hardware bring-up
- Reach shell/SSH over USB first.
- Validate display, touch and Wi-Fi.
- Diagnose from logs and update `NOTES.md` after each attempt.

## Safety boundary

Stop before any operation that writes to the tablet: `fastboot flash`, `fastboot erase`, changing active slot, flashing super/dynamic partitions, disabling verification or wiping. Before any such operation, show the exact command, explain what it changes, provide the recovery procedure, and wait for explicit approval.

## References

- Google Pixel kernel build guide: https://source.android.com/docs/setup/build/building-pixel-kernels
- Droidian kernel compilation: https://github.com/droidian/porting-guide/blob/master/kernel-compilation.md
- Droidian rootfs creation: https://github.com/droidian/porting-guide/blob/master/rootfs-creation.md
- Halium docs: https://docs.halium.org/
