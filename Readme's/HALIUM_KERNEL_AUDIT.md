# Halium kernel audit

## Active build target

- Device: Pixel Tablet `tangorpro`, Tensor G2 / GS201
- Architecture: arm64
- Port stack: Halium 13 + Droidian Phosh
- Kernel source branch: `android-gs-tangorpro-5.10-android13-qpr3`
- Kernel/module sources: all projects in the exact Google kernel manifest for that branch.

The exact branch is listed in Google's kernel manifest refs. Its `default.xml` includes:
- `kernel/common`
- `kernel/gs`
- `kernel/devices/google/tangorpro`
- Google AOC/AOC IPC, display, GPU, GXP GS201, touch, WLAN and other module source projects
- Google kernel build tools and boot-image tooling

The manifest provides a top-level `build_tangorpro.sh` linkfile. The build workflow validates this entrypoint and the module source checkout before compilation.

## Compatibility gate

The user's specified factory package `CP3A.261005.002.A1` is listed by Google as Android 17.0.0. The user reports Android 16 installed. The exact installed build and factory image must be reconciled before packaging.

Google separately lists `android-gs-tangorpro-6.1-android16` for Android 16. The selected 5.10 Android 13 kernel and its modules must not be mixed with 6.1 Android 16/17 vendor modules. If the installed firmware requires 6.1, the Android 13/5.10 port is not a safe match for that firmware. Do not downgrade firmware or bootloader.

## Halium configuration

The repo's `droidian/tangorpro.fragment` requests:
- `CONFIG_CGROUP_DEVICE=y`
- `CONFIG_CGROUP_PIDS=y`
- `CONFIG_PID_NS=y`
- `CONFIG_USER_NS=y`

Droidian's porting guide describes using kernel config fragments via `KERNEL_CONFIG_USE_FRAGMENTS=1` in its Debian kernel packaging workflow, with the fragment under the kernel source's `droidian/` directory. The current Google Bazel build integration must be inspected and proven to consume the fragment; merely having the fragment in the port repo is not proof.

The built `.config` must be checked for the four options plus binder/binderfs, namespaces, cgroups, tun, overlayfs, FUSE and filesystems required by the Halium userspace.

## Module rules

Build every module from the same `android-gs-tangorpro-5.10-android13-qpr3` manifest. Record module vermagic and compare it with the kernel and exact factory vendor_dlkm/system_dlkm contents. Never mix 5.10 and 6.1 modules.

## Validation still required

1. Complete the 5.10 kernel and module build.
2. Inspect the actual final Kconfig and dist outputs.
3. Inspect the verified factory image's boot/vendor_boot, DTB/DTBO, vendor modules and partition layout.
4. Confirm the 5.10 output matches the firmware generation before creating any boot package.
5. After a separately approved test boot, run `lxc-checkconfig` and validate binder, cgroups, namespaces, USB networking and hardware.

A successful compile is not proof of boot compatibility or working display, touch or Wi-Fi.
