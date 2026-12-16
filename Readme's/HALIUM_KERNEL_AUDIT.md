# Halium kernel audit

## Active build target

- Device: Pixel Tablet `tangorpro`, Tensor G2 / GS201
- Architecture: arm64
- Port stack: Halium 13 + Droidian Phosh
- Requested kernel source: `android-gs-tangorpro-5.10-android13-qpr3`
- The exact 5.10 manifest branch exists and supplies the TangorPro build script and matching Google module source projects.

## Factory compatibility evidence

The verified Google factory package `CP3A.261005.002.A1` is Android 17.0.0 and has:
- Stock kernel: `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`
- `vendor_dlkm`: 319 modules, all vermagic 6.1.x (259 modules are from a second 6.1.162 build ID; one is 6.1.75).
- `system_dlkm`: 59 modules, all vermagic `6.1.162-android14-11-g9dd05ae3a1de-ab16261587`.
- No 5.10 modules in either stock DLKM image.
- Split boot chain: boot v4, init_boot v4, vendor_boot v4, vendor_kernel_boot v4, dtbo and separate DLKM images.

This proves the supplied CP3A package is not a matching Android 13 / 5.10 vendor stack. A 5.10 kernel cannot load the stock 6.1 modules. Replacing all stock modules with 5.10 builds would still require validating vendor userspace/kernel ABI, device-tree compatibility and every hardware driver. Do not claim this combination is bootable or package it as flashable without evidence.

Google separately lists `android-gs-tangorpro-6.1-android16`. If the installed tablet is Android 16, its exact factory/build identity must be confirmed. The supplied CP3A package is Android 17. Do not downgrade firmware.

## Halium configuration

The repo's `droidian/tangorpro.fragment` requests:
- `CONFIG_CGROUP_DEVICE=y`
- `CONFIG_CGROUP_PIDS=y`
- `CONFIG_PID_NS=y`
- `CONFIG_USER_NS=y`

Droidian's official porting guide describes `KERNEL_CONFIG_USE_FRAGMENTS=1` in its Debian kernel packaging workflow, with fragments under the kernel source's `droidian/` directory. The Google GKI build can also source a shell config via `GKI_DEFCONFIG_FRAGMENT`; the repo's `configs/tangorpro-gki-build.config` is intended to append the Halium fragment and apply the required options. The final generated `.config` must prove that this mechanism worked.

## Matching modules

Build every module from the same `android-gs-tangorpro-5.10-android13-qpr3` manifest. Record module vermagic and compare it with the selected factory package. Never copy 6.1 modules into the 5.10 output.

## Required validation

1. Complete the 5.10 kernel/module build and inspect final .config, kernel release, DTBs, module vermagic and dist outputs.
2. Decide whether 5.10 can run with the selected vendor/userspace. The CP3A stock DLKM modules are 6.1.x, so they are not usable with 5.10.
3. If 5.10 cannot be paired with the actual firmware, document the exact blocker and use a matching Android 16/17 6.1 source+module stack as the technically viable alternative. Do not downgrade firmware.
4. After separately approved test boot, run `lxc-checkconfig` and validate binder, cgroups, namespaces, USB networking and hardware.

A successful compile is not proof of boot compatibility or working display, touch or Wi-Fi.
