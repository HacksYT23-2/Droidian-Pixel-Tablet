#!/usr/bin/env python3
"""Build a text-only CP1A stock hardware reference from a factory audit tree."""
from __future__ import annotations
import argparse
import hashlib
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

def text_file(path: Path, required: bool = True) -> str:
    if not path.is_file():
        if required:
            raise FileNotFoundError(f"Missing stock audit input: {path}")
        return ""
    return path.read_text(errors="replace")

def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def parse_props(path: Path) -> dict[str, str]:
    result = {}
    for line in text_file(path).splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            key, value = line.split("=", 1)
            result[key] = value
    return result

def lines(path: Path) -> list[str]:
    return [x.strip() for x in text_file(path).splitlines() if x.strip() and not x.lstrip().startswith("#")]

def vintf_inventory(root: Path) -> list[dict]:
    if not root.is_dir():
        raise FileNotFoundError(f"Missing VINTF directory: {root}")
    items = {}
    for path in sorted(root.rglob("*.xml")):
        try:
            root_element = ET.parse(path).getroot()
        except ET.ParseError as exc:
            raise ValueError(f"Invalid VINTF XML {path}: {exc}") from exc
        for hal in root_element.findall(".//hal"):
            name = (hal.findtext("name") or "").strip()
            if not name:
                continue
            transport = (hal.get("transport") or hal.get("format") or "").strip()
            key = (name, transport)
            item = items.setdefault(key, {"name": name, "transport_or_format": transport, "instances": set(), "files": set()})
            item["files"].add(str(path.relative_to(root)))
            for interface in hal.findall("interface"):
                iface = (interface.findtext("name") or "").strip()
                for instance in interface.findall("instance"):
                    value = (instance.text or "").strip()
                    if value:
                        item["instances"].add(f"{iface}/{value}" if iface else value)
            for fqname in hal.findall("fqname"):
                value = (fqname.text or "").strip()
                if value:
                    item["instances"].add(value)
    return [
        {"name": v["name"], "transport_or_format": v["transport_or_format"],
         "instances": sorted(v["instances"]), "files": sorted(v["files"])}
        for v in sorted(items.values(), key=lambda x: x["name"])
    ]

def matches(value: str, pattern: str) -> list[str]:
    return sorted(set(re.findall(pattern, value, flags=re.MULTILINE)))

def sdk_to_vendor_api_level(sdk_api: int) -> int:
    # AOSP system/core libvendorsupport/version_props.cpp:
    # Android SDK API < 35 keeps its numeric vendor API level. SDK 35 maps
    # to 202404 and subsequent SDK levels advance the YYYYMM vendor API by 100.
    if sdk_api < 35:
        return sdk_api
    return 202404 + (sdk_api - 35) * 100

def derive_vendor_api_level(props: dict[str, str]) -> dict:
    try:
        first_api = int(props["ro.product.first_api_level"])
        board_api = int(props["ro.board.api_level"])
        frozen = props["ro.board.api_frozen"].lower() == "true"
    except (KeyError, ValueError) as exc:
        raise ValueError(f"Cannot derive CP1A vendor API level from vendor build.prop: {exc}") from exc

    first_vendor_api = sdk_to_vendor_api_level(first_api)
    if frozen:
        derived = min(board_api, first_vendor_api)
        method = "min(ro.board.api_level, AVendorSupport_getVendorApiLevelOf(ro.product.first_api_level))"
    else:
        derived = first_vendor_api
        method = "AVendorSupport_getVendorApiLevelOf(ro.product.first_api_level)"
    return {
        "ro_product_first_api_level": first_api,
        "ro_board_api_level": board_api,
        "ro_board_api_frozen": frozen,
        "derived_ro_vendor_api_level": derived,
        "method": method,
        "matching_droidian_rootfs_api_candidate": derived if derived < 10000 else None,
        "basis": "AOSP vendor API level calculation; compare with the actual device's runtime ro.vendor.api_level before treating as final",
    }

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--audit-root", type=Path, default=Path("factory-audit"))
    ap.add_argument("--out-dir", type=Path, default=Path("factory-audit/hardware-reference"))
    args = ap.parse_args()
    audit = args.audit_root
    vendor = audit / "vendor-inspection"
    dlkm = audit / "dlkm-metadata"
    out = args.out_dir
    out.mkdir(parents=True, exist_ok=True)

    prop_file = vendor / "build.prop"
    props = parse_props(prop_file)
    expected = {
        "ro.product.vendor.device": "tangorpro",
        "ro.product.vendor.model": "Pixel Tablet",
        "ro.vendor.build.id": "CP1A.260505.005",
        "ro.vendor.build.version.release": "16",
        "ro.vendor.build.version.sdk": "36",
    }
    mismatch = {k: {"expected": v, "actual": props.get(k)} for k, v in expected.items() if props.get(k) != v}
    if mismatch:
        raise ValueError("Vendor partition does not match CP1A reference: " + json.dumps(mismatch, sort_keys=True))
    vendor_api = derive_vendor_api_level(props)
    if vendor_api["matching_droidian_rootfs_api_candidate"] != 33:
        raise ValueError(
            "The CP1A vendor API calculation no longer supports the configured API 33 rootfs candidate: "
            + json.dumps(vendor_api, sort_keys=True)
        )

    files = {
        "tangorpro_init": vendor / "init/init/hw/init.tangorpro.rc",
        "gs201_init": vendor / "init/init/hw/init.gs201.rc",
        "usb_init": vendor / "init/init/hw/init.gs201.usb.rc",
        "display_script": vendor / "init.display.sh",
        "insmod_script": vendor / "insmod.sh",
        "common_module_config": vendor / "init.common.cfg",
        "device_module_config": dlkm / "vendor_dlkm/etc/init.insmod.tangorpro.cfg",
        "vendor_modules_load": dlkm / "vendor_dlkm/lib/modules/modules.load",
        "system_modules_load": dlkm / "system_dlkm/lib/modules/modules.load",
        "early_module_inventory": audit / "vendor_kernel_boot-modules.txt",
    }
    contents = {key: text_file(path) for key, path in files.items()}
    vendor_modules = lines(files["vendor_modules_load"])
    system_modules = lines(files["system_modules_load"])
    early_modules = [Path(x).name for x in contents["early_module_inventory"].splitlines() if x.strip()]
    vendor_inventory_file = audit / "vendor_dlkm-modules.txt"
    vendor_inventory = [Path(x).name for x in lines(vendor_inventory_file)]

    required_vendor_load = ["synadhd.ko", "nvt_touch.ko", "goog_touch_interface.ko", "mali_kbase.ko", "mali_pixel.ko"]
    missing_vendor_load = [x for x in required_vendor_load if x not in vendor_modules]
    if missing_vendor_load:
        raise ValueError("Expected CP1A vendor modules.load entries missing: " + ", ".join(missing_vendor_load))
    required_vendor_inventory = ["google_dock.ko", "pogo_transport.ko"]
    missing_vendor_inventory = [x for x in required_vendor_inventory if x not in vendor_inventory]
    if missing_vendor_inventory:
        raise ValueError("Expected CP1A dock/pogo modules missing from vendor_dlkm: " + ", ".join(missing_vendor_inventory))
    required_device_cfg = ["synadhd.ko", "snd-soc-cs35l41-spi.ko", "nvt_touch.ko"]
    missing_device_cfg = [x for x in required_device_cfg if not re.search(rf"(?m)^modprobe\|{re.escape(x)}$", contents["device_module_config"])]
    if missing_device_cfg:
        raise ValueError("Expected device-specific module-load entries missing: " + ", ".join(missing_device_cfg))
    early_storage = [x for x in early_modules if re.search(r"ufs|fips", x, re.I)]
    if not early_storage:
        raise ValueError("No UFS/FIPS module found in vendor_kernel_boot inventory")

    hals = vintf_inventory(vendor / "vintf/vintf/manifest")
    hal_names = sorted({x["name"] for x in hals})
    expected_hals = [
        "android.hardware.audio", "android.hardware.bluetooth", "android.hardware.camera.provider",
        "android.hardware.graphics.allocator", "android.hardware.graphics.composer3",
        "android.hardware.health", "android.hardware.power", "android.hardware.sensors",
        "android.hardware.thermal", "android.hardware.usb", "android.hardware.usb.gadget",
        "android.hardware.wifi.hostapd", "android.hardware.wifi.supplicant",
    ]
    service_dir = vendor / "bin-hw/hw"
    services = sorted(p.name for p in service_dir.iterdir() if p.is_file()) if service_dir.is_dir() else []
    expected_services = [
        "android.hardware.audio.service",
        "android.hardware.bluetooth@1.1-service.synabtlinux",
        "android.hardware.sensors-service.multihal",
    ]
    tangorpro = contents["tangorpro_init"]
    gs201 = contents["gs201_init"]
    usb = contents["usb_init"]
    sysfs = {
        "nvt_touch": matches(tangorpro, r"/sys/devices/platform/10d10000\.spi/[^ \n]+"),
        "goog_touch_interface": matches(tangorpro, r"/sys/devices/virtual/goog_touch_interface/[^ \n]+"),
        "display": matches(tangorpro, r"/sys/devices/platform/exynos-drm/[^ \n]+"),
        "pogo_dock": matches(tangorpro, r"/sys/devices/platform/google,pogo/[^ \n]+"),
        "aoc": matches(tangorpro, r"/sys/devices/platform/19000000\.aoc/[^ \n]+"),
        "battery_charger": matches(gs201, r"/sys/(?:devices/platform/google,(?:battery|charger)|class/power_supply)/[^ \n]+"),
    }
    panel_prop_referenced = "ro.boot.primary_panel_drv" in contents["display_script"]
    panel_report = text_file(audit / "init-boot-panel-properties.txt", required=False)
    panel_values = matches(panel_report, r"ro\.boot\.primary_panel_drv[= ]+([A-Za-z0-9_.-]+)")
    panel_fallback = matches(contents["display_script"], r'(?m)^\s*panel_drv="([^"]+)"')
    controller = matches(usb, r'(?m)^\s*setprop sys\.usb\.controller "([^"]+)"')

    input_hashes = {str(p.relative_to(audit)): digest(p) for p in files.values()}
    input_hashes[str(vendor_inventory_file.relative_to(audit))] = digest(vendor_inventory_file)
    data = {
        "baseline": {
            "device": "tangorpro",
            "model": props["ro.product.vendor.model"],
            "vendor_fingerprint": props["ro.vendor.build.fingerprint"],
            "build_id": props["ro.vendor.build.id"],
            "android_release": props["ro.vendor.build.version.release"],
            "android_sdk": props["ro.vendor.build.version.sdk"],
            "vendor_api": vendor_api,
            "kernel_release_candidates": text_file(audit / "kernel-release-candidates.txt", False).splitlines(),
        },
        "vintf": {
            "inventory": hals,
            "expected_hal_entries_present": [x for x in expected_hals if x in hal_names],
            "expected_hal_entries_missing": [x for x in expected_hals if x not in hal_names],
        },
        "vendor_services": {
            "inventory": services,
            "expected_services_present": [x for x in expected_services if x in services],
            "expected_services_missing": [x for x in expected_services if x not in services],
        },
        "kernel_modules": {
            "vendor_modules_load": vendor_modules,
            "vendor_dlkm_module_inventory": vendor_inventory,
            "system_modules_load": system_modules,
            "vendor_kernel_boot_modules": early_modules,
            "early_ufs_fips_modules": early_storage,
            "device_specific_module_config": contents["device_module_config"].splitlines(),
        },
        "init_integration": {
            "common_modules_ready_trigger_present": "vendor.common.modules.ready" in contents["common_module_config"],
            "tangorpro_device_ready_trigger_present": "vendor.device.modules.ready" in contents["device_module_config"],
            "tangorpro_modules": required_device_cfg,
            "sysfs_path_references": sysfs,
            "usb_controller": controller,
            "display_panel_property_selector_present": panel_prop_referenced,
            "panel_property_values_found_in_init_boot": panel_values,
            "panel_driver_fallback_when_property_empty": panel_fallback,
        },
        "input_sha256": input_hashes,
        "vendor_api_compatibility": vendor_api,
        "interpretation": {
            "stock_factory_reference_validated": True,
            "droidian_hardware_status": "Untested",
            "physical_tablet_tested": False,
            "warning": "Stock declarations and module presence do not prove the services or features work under Droidian.",
        },
    }
    json_path = out / "tangorpro-cp1a-hardware-reference.json"
    json_path.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")
    md = [
        "# TangorPro CP1A stock hardware reference",
        "",
        "Evidence: extracted from the official CP1A.260505.005 factory package in CI. This is a stock Android reference, not a Droidian runtime test.",
        "",
        "## Baseline",
        "",
        f"- Vendor fingerprint: {props['ro.vendor.build.fingerprint']}",
        f"- Android release/API: {props['ro.vendor.build.version.release']} / {props['ro.vendor.build.version.sdk']}",
        f"- Derived vendor API level: {vendor_api['derived_ro_vendor_api_level']} (first API {vendor_api['ro_product_first_api_level']}, frozen board API {vendor_api['ro_board_api_level']})",
        f"- Droidian rootfs API candidate: {vendor_api['matching_droidian_rootfs_api_candidate']} based on the AOSP vendor API calculation; confirm against runtime ro.vendor.api_level before a final compatibility claim.",
        "- Note: Android 14 QPR3 and later deprecate ro.vndk.version; use the vendor API properties instead of assuming the current Android SDK level equals the vendor interface level.",
        f"- Stock display script dynamically selects the panel using ro.boot.primary_panel_drv: {'yes' if panel_prop_referenced else 'no'}",
        f"- Panel property value found in init_boot extraction: {', '.join(panel_values) if panel_values else 'not present in the init_boot ramdisk; runtime value remains unverified'}",
        f"- Stock display-script fallback when the property is empty: {', '.join(panel_fallback) if panel_fallback else 'not found'}",
        "",
        "## HAL declarations",
        "",
        *[f"- {name}" for name in hal_names],
        "",
        "## Device module load sequence",
        "",
        "- Common vendor init loads system and vendor modules from their modules.load metadata and sets vendor.common.modules.ready.",
        "- TangorPro-specific config loads synadhd.ko, snd-soc-cs35l41-spi.ko and nvt_touch.ko, then sets device/all-module readiness properties.",
        "- Vendor DLKM contains touch, stylus, Mali GPU, Synaptics Wi-Fi, Google dock/pogo and charger-related modules; modules.load and the filesystem inventory are reported separately.",
        "- UFS/FIPS modules are inventoried from vendor_kernel_boot separately because they are needed before normal DLKM loading.",
        "",
        "## Stock sysfs anchors",
        "",
        *[f"- {key}: {len(values)} referenced paths" for key, values in sysfs.items()],
        f"- USB controller: {', '.join(controller) if controller else 'not found'}",
        "",
        "## Interpretation",
        "",
        "This report proves stock factory declarations and load configuration only. It does not prove that Android HAL services can be started inside Halium, that libhybris bridges them to Phosh, or that any requested feature works under Droidian.",
        "",
        "## Feature matrix",
        "",
        "| Feature | Droidian status |",
        "|---|---|",
        *[f"| {name} | Untested |" for name in ["Display", "Touch", "GPU", "Wi-Fi", "Bluetooth", "Audio", "Charging", "Sensors", "Cameras", "USB", "Suspend/resume", "Dock"]],
        "",
        f"Machine-readable source report: {json_path.name}",
        "",
    ]
    (out / "README.md").write_text("\n".join(md))
    print(f"Stock hardware reference written: {json_path}")
    print(f"VINTF HAL entries: {len(hals)}")
    print(f"Vendor modules.load entries: {len(vendor_modules)}")
    print(f"Early UFS/FIPS modules: {len(early_storage)}")
    print("Droidian feature state: Untested")
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (FileNotFoundError, ValueError, OSError) as exc:
        print(f"stock hardware reference audit FAILED: {exc}", file=sys.stderr)
        raise SystemExit(1)
