# Halium kernel audit

## Active target

The active target is Droidian/Phosh on Pixel Tablet (tangorpro), using the user's stated Halium 13 base/GSI and an Android 16-era device kernel.

The previous audit below was made against an older Android 13 / Linux 5.10 factory image. It is historical and must not be used as the current device's config report.

## Historical Android 13 / 5.10 findings

The older factory kernel was reported to include binder/binderfs, ashmem, seccomp, cgroups, freezer, CPU and memory accounting, network namespaces, UTS namespaces, bridge, veth, tun, loop, ext4, F2FS, FUSE and overlayfs.

That old audit reported these options disabled: `CONFIG_PID_NS`, `CONFIG_USER_NS`, `CONFIG_CGROUP_PIDS`, and `CONFIG_CGROUP_DEVICE`.

The repo fragment enables those four options, but they have not yet been verified in the active Android 16 kernel build.

## Current source branch

Google's Pixel kernel documentation maps Pixel Tablet (tangorpro) to kernel manifest `android-gs-tangorpro-6.1-android16`, GKI branch `android14-6.1`, and top-level Kleaf/Bazel build entrypoint `build_tangorpro.sh`.

## Required validation

1. Build the exact Android 16 TangorPro kernel.
2. Extract the actual generated `.config` and confirm all Halium/LXC options, binder/binderfs, namespaces, cgroups, required filesystems, networking and tun.
3. Inspect module outputs and compare module names/versions against factory `vendor_dlkm` and `system_dlkm` images.
4. Confirm DTB/DTBO and boot artifact compatibility against the user's exact factory package.
5. Boot to a shell and run `lxc-checkconfig` plus binder, cgroup and namespace checks.

## Important

A kernel compile does not prove the kernel boots Android or Halium. A kernel artifact does not prove display, touch or Wi-Fi work. Do not flash until the boot chain has been audited and the user has approved the exact write commands.
