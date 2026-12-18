# System Launcher Rodin Global

A HyperOS system launcher replacement for the **POCO X7 Pro (rodin)** with **bootloop protection** and **permanent POCO Launcher removal**.

## Project Information

- Project: System Launcher Rodin Global
- Version: v2.0
- Developer: Mohamed Zaitoon (ZaitXCode)
- Device: POCO X7 Pro (rodin)
- ROM: HyperOS 4 Global
- Android: 17
- SDK: 37
- Architecture: ARM64

## ✨ New Features in v2.0 (Enhanced)

### 🛡️ Bootloop Protection
- **3-boot failure detection**: If device fails to boot 3 times consecutively, automatically enables **recovery mode**
- **Recovery mode**: Re-enables POCO Launcher and restores original `ro.miui.product.home` property, allowing device to boot normally
- **User can disable module via recovery** (TWRP/OFox) or ADB when in recovery mode
- **Boot counter** persists across reboots, resets on successful boot

### 🔒 Permanent POCO Launcher Removal
- **Early boot enforcement** (`post-fs-data.sh`): Sets `ro.miui.product.home=com.miui.home` **BEFORE zygote starts**
- **Filesystem-level hiding**: Whiteout (KernelSU) or `.replace` (Magisk/APatch) prevents POCO Launcher from being scanned
- **Package disabling**: `pm disable` prevents POCO Launcher from running even if filesystem hide fails
- **No more POCO Launcher restoration** after reboot - it's permanently hidden until module is disabled/removed

### ⚡ Enhanced Stability
- **Race condition prevention**: Property set before OverlayManagerService initializes
- **Dual enforcement**: `post-fs-data.sh` (early) + `service.sh` (late) ensures launcher is home
- **Automatic rollback** on repeated failures
- **Better conflict detection** with other launcher modules

## Features (from v1.0)

- Replaces POCO Launcher with the HyperOS system launcher.
- Integrates HyperOS Launcher as a system application.
- Preserves HyperOS Recents and gesture functionality.
- Supports the POCO X7 Pro Global ROM configuration.
- Includes device and Android version compatibility checks.
- Restores POCO Launcher when the module is disabled or removed.

## Requirements

- POCO X7 Pro (rodin) only.
- HyperOS 4 Global ROM.
- Android 17 (SDK 37).
- Root access through Magisk, KernelSU or APatch.
- A compatible Meta Module is required.
- NoMount is recommended.
- Apk Protection Patch is mandatory.

## Installation

**IMPORTANT: Follow the installation order below.**

### 1. NoMount — Meta Module — REQUIRED

Install NoMount first:

https://github.com/maxsteeel/nomount

Follow the developer's installation instructions.

### 2. Apk Protection Patch — REQUIRED

Install Apk Protection Patch:

https://gitlab.com/mods-center/Apk-Protection-Patch

This patch is a mandatory prerequisite for this project.

Follow the patch developer's installation instructions and verify compatibility with your ROM and root environment.

### 3. System Launcher Rodin Global — REQUIRED

Download the latest release:

https://github.com/zaitxcode/System-Launcher-Rodin-Global/releases

Flash the following ZIP through your root manager:

`system-launcher-rodin-global-v2.0.zip`

Reboot your device after installation.

### 4. HyperOS Rust Launcher Mod — OPTIONAL

For additional Dock Bar customization, install:

https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod

This modification is optional and is not required for the system launcher to function.

Follow its developer's installation instructions.

## Installation Order Summary

1. NoMount — Meta Module.
2. Apk Protection Patch — Required.
3. System Launcher Rodin Global — Required.
4. HyperOS Rust Launcher Mod — Optional (Dock Bar customization).

## Compatibility

This module is exclusively designed for:

| Property | Supported configuration |
|---|---|
| Device | POCO X7 Pro |
| Codename | rodin |
| HyperOS | 4 Global |
| Android | 17 |
| SDK | 37 |
| Region | Global |
| Architecture | ARM64 |

Installation on unsupported devices, Android versions or ROM regions is not supported.

## How Bootloop Protection Works

```
Boot 1 (after install):     Normal enforcement, sets recovery flag for next boot
Boot 2 (normal):            Normal enforcement, resets boot counter on success
Boot 3 (if failed):         Normal enforcement, increments counter
Boot 4 (if failed again):   ENABLES RECOVERY MODE -> POCO Launcher restored, property reverted
Boot 5+ (in recovery mode): Skips all enforcement, allows user to disable module
```

**Recovery mode indicators:**
- File `/data/adb/modules/system_launcher_rodin_global/.recovery_mode` exists
- POCO Launcher is re-enabled
- `ro.miui.product.home` reverts to `com.mi.android.globallauncher`
- Device boots normally with POCO Launcher

**To recover from bootloop:**
1. Boot to recovery (TWRP/OFox) or use ADB
2. Delete `/data/adb/modules/system_launcher_rodin_global/.recovery_mode`
3. Or disable/remove the module via recovery file manager
4. Reboot

## Important Notes

- Back up your important data before installing.
- Disable other launcher replacement modules.
- Do not install incompatible overlays or launcher modifications.
- Third-party modules are maintained by their respective developers.
- Apk Protection Patch modifies Android application protection behavior. Review its documentation and security implications before installation.
- NoMount and other Meta Modules must be compatible with your root environment.
- **Bootloop protection activates after 3 consecutive failed boots** - this gives you time to identify issues before auto-recovery kicks in.

## Removing the Module

1. Open your root manager.
2. Disable or remove System Launcher Rodin Global.
3. Reboot your device.

POCO Launcher should become available again with a fresh layout.

## Troubleshooting

**If you experience launcher crashes or black screen:**
1. Disable the launcher module through your root manager.
2. Reboot the device.
3. Check for conflicts with other launcher and overlay modules.

**If device bootloops (stuck on logo):**
1. Wait for 3 failed boots - recovery mode will auto-enable
2. Device will boot with POCO Launcher restored
3. Disable/remove the module via root manager or recovery
4. Reboot

**If POCO Launcher doesn't come back after removing module:**
1. Ensure module is fully removed (not just disabled)
2. Reboot twice
3. Check `/product/priv-app/MiLauncherGlobal` exists

## Technical Details

### Files Installed

| Path | Purpose |
|---|---|
| `system/product/priv-app/HyperOSLauncher/HyperOSLauncher.apk` | The launcher as privileged system app |
| `system/product/etc/permissions/privapp-permissions-miuihome.xml` | Privileged permission whitelist |
| `system/product/overlay/MiuiHomeRecentsOverlay/` | Fallback Recents overlay (removed if ROM has native) |
| `system.prop` | `ro.miui.product.home=com.miui.home` |
| `post-fs-data.sh` | **Early boot enforcement (NEW in v2.0)** |
| `service.sh` | Late boot enforcement with bootloop protection |
| `customize.sh` | Install-time checks and setup |
| `system/product/priv-app/MiLauncherGlobal` | Whiteout/.replace to hide POCO Launcher |

### Bootloop Protection Files (Runtime)

| File | Purpose |
|---|---|
| `/data/adb/modules/system_launcher_rodin_global/.boot_count` | Consecutive failed boot counter |
| `/data/adb/modules/system_launcher_rodin_global/.recovery_mode` | Recovery mode flag |
| `/data/adb/modules/system_launcher_rodin_global/.bootloop_protect` | Protection marker |

## Credits

### Original Project
This project is based on the original work:

**HyperOS Launcher for POCO**
- Original developer: haoyu-UT
- Original repository: https://github.com/haoyu-UT/HyperOS-Launcher-for-POCO

### Rodin Global Adaptation
- Developer and maintainer: Mohamed Zaitoon
- Project identity: ZaitXCode
- Device adaptation: POCO X7 Pro (rodin)
- HyperOS Global compatibility and maintenance.
- **v2.0 Enhancements**: Bootloop protection, permanent POCO removal, early boot enforcement

The original project developer's contributions and MIT license are acknowledged.

## Third-Party Projects

- NoMount: https://github.com/maxsteeel/nomount
- Apk Protection Patch: https://gitlab.com/mods-center/Apk-Protection-Patch
- HyperOS Rust Launcher Mod: https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod

All third-party projects belong to their respective developers.

## Updates

GitHub Releases: https://github.com/zaitxcode/System-Launcher-Rodin-Global/releases

## Disclaimer

This is an independent community project.

It is not affiliated with, endorsed by, or supported by Xiaomi or POCO.

HyperOS, MIUI and POCO are trademarks of their respective owners.

Xiaomi applications and proprietary components remain the property of Xiaomi and their respective licensors.

Use this modification at your own risk.

The original project's MIT license is retained.