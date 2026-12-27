# Droidian TangorPro port plan

## Scope and primary baseline

Primary target: Google Pixel Tablet (`tangorpro`, Tensor G2 / GS201, arm64), official Android 16 CP1A.260505.005 factory baseline, Linux 6.1.145.

The CP1A factory ZIP and SHA-256 are validated by CI. This does not prove the physical tablet is currently on CP1A. Before a flash plan, read the installed build fingerprint and active slot from the device and match them to the official factory package.

## Engineering sequence

### 1. Immutable stock baseline
- Verify official factory ZIP SHA-256.
- Inventory boot, init_boot, vendor_boot, vendor_kernel_boot, dtbo, DLKM and vbmeta images.
- Extract VINTF manifests, stock init files, module load lists, early ramdisk modules and relevant build properties.
- Record file hashes for every inspected stock text input.
- Distinguish image file sizes from actual GPT partition capacities.

### 2. CP1A Linux 6.1.145 kernel
- Sync `android-gs-tangorpro-6.1-android16`.
- Pin Android Common Kernel `android14-6.1.145_r00`.
- Apply the Halium fragment through the real GS201 Kleaf config filegroup.
- Verify the final generated `.config`.
- Build kernel and required device modules.
- Compare stock and built vermagic plus selected symbol CRCs.
- Fail closed if the kernel release or an early storage module name differs from the CP1A factory source without an explicit review.

### 3. Early storage and Halium initramfs
- Select the early vendor ramdisk containing `fips140.ko`, `ufs-exynos-gs.ko` and `ufs-pixel-fips140.ko`.
- Merge the CP1A-matched early modules into the generic Halium ARM64 initramfs.
- Support CP1A's flat `/lib/modules/` layout.
- Verify the Android KMI for each early module.
- Rebuild `modules.dep`, validate every ordered `modules.load` entry, and verify `modprobe -n` resolution.
- Build and hash the integrated initramfs.

### 4. Userspace compatibility
- CP1A vendor properties include first API level 33 and frozen board API level 202504. AOSP's current vendor API conversion derives vendor API 33 for this device.
- API33 is therefore the source-backed Droidian rootfs/GSI candidate, despite Android framework SDK36.
- Validate the actual runtime `ro.vendor.api_level` on the tablet before finalizing the userspace pairing.
- Validate generic Phosh rootfs and embedded Halium GSI independently.
- A successful generic rootfs build does not prove the GSI boots with this vendor or that libhybris works.

### 5. Real TangorPro adaptation package
Do not ship the generated documentation-only adaptation skeleton as a functional device package. Build an actual package from audited CP1A facts:
- init and fstab integration based on stock files and Halium's own init model;
- module load ordering and module dependencies;
- udev permissions and sysfs permissions for touch, display, sensors, charging and dock;
- firmware and userspace service dependencies;
- VINTF/HAL bridge compatibility and service launch strategy;
- USB gadget / RNDIS networking and first-boot SSH;
- panel selection must use the runtime `ro.boot.primary_panel_drv`; do not assume the stock fallback equals the physical panel.

Each installed file must have a named source and a test proving it is used.

### 6. Android boot-chain packaging
Only after the previous gates:
- unpack stock CP1A headers and boot metadata;
- determine which partitions truly need to change;
- construct boot, init_boot, vendor_boot, vendor_kernel_boot and DTBO only if the required handoff is understood;
- keep stock vendor, vendor_dlkm and system_dlkm untouched unless an exact matching rebuild is necessary and justified;
- validate every output against actual GPT partition capacity, AVB/vbmeta descriptors, chained vbmeta and rollback rules;
- compare exact stock image hashes/headers;
- produce stock backups and a tested restore package.

Factory image file sizes are not substitutes for GPT partition capacities.

### 7. Physical hardware qualification
Use the exact CP1A candidate on the physical tablet only after a safe restore plan exists. Test and preserve evidence for every row:

| Feature | Required proof | Current status |
|---|---|---|
| Display | panel selected, DRM connector/modes, stable compositor | Untested |
| Touch | touch device events, gestures and stylus | Untested |
| GPU | renderer identifies Mali, accelerated compositing | Untested |
| Wi-Fi | firmware, interface, scan, connect, traffic | Untested |
| Bluetooth | controller init, scan, pair, audio/profile tests | Untested |
| Audio | codec/amp/card detection, playback and capture | Untested |
| Charging | USB/PD charging, battery/charger telemetry | Untested |
| Sensors | enumerate and read accelerometer/gyro/light/proximity | Untested |
| Cameras | enumerate front/rear sensors, preview and capture | Untested |
| USB | gadget mode, RNDIS/ADB, host behavior | Untested |
| Suspend/resume | enter suspend, wake sources, repeated cycles | Untested |
| Dock | pogo detect, power, USB/audio/input as exposed | Untested |

Do not mark a feature Working from kernel module presence or stock Android configuration. Do not mark Broken until a repeatable Droidian runtime failure is recorded.

## Flash safety gates

No flash/erase/format/slot-change command has been executed. No flash instructions are authorized until:
1. installed `ro.build.fingerprint`, active slot and fastbootd availability are read from the physical tablet;
2. exact factory ZIP and checksum match the installed build;
3. all target partitions, GPT capacities and AVB chain are verified;
4. off-device stock backups and exact recovery images are available;
5. the user receives an ordered, reversible restore procedure before any device write.

## Evidence labels

- **Built:** a CI job produced the artifact.
- **Validated in CI:** a CI test or audit passed and its report is available.
- **Boot-tested on device:** a physical Pixel Tablet booted that exact artifact and retained logs.

A CI pass, GSI build, stock module inventory or QEMU boot is not a physical device test.