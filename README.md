# System Launcher Rodin Global

A HyperOS system launcher replacement for the **POCO X7 Pro (rodin)**.

## Project Information

- Project: System Launcher Rodin Global
- Version: v1.0
- Developer: Mohamed Zaitoon (ZaitXCode)
- Device: POCO X7 Pro (rodin)
- ROM: HyperOS 4 Global
- Android: 17
- SDK: 37
- Architecture: ARM64

## Features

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

`system-launcher-rodin-global-v1.0.zip`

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

## Important Notes

- Back up your important data before installing.
- Disable other launcher replacement modules.
- Do not install incompatible overlays or launcher modifications.
- Third-party modules are maintained by their respective developers.
- Apk Protection Patch modifies Android application protection behavior. Review its documentation and security implications before installation.
- NoMount and other Meta Modules must be compatible with your root environment.

## Removing the Module

1. Open your root manager.
2. Disable or remove System Launcher Rodin Global.
3. Reboot your device.

POCO Launcher should become available again.

## Troubleshooting

If you experience launcher crashes or a black screen:

1. Disable the launcher module through your root manager.
2. Reboot the device.
3. Check for conflicts with other launcher and overlay modules.

## Credits

### Original Project

This project is based on the original work:

**HyperOS Launcher for POCO**

- Original developer: haoyu-UT
- Original repository:
  https://github.com/haoyu-UT/HyperOS-Launcher-for-POCO

### Rodin Global Adaptation

- Developer and maintainer: Mohamed Zaitoon
- Project identity: ZaitXCode
- Device adaptation: POCO X7 Pro (rodin)
- HyperOS Global compatibility and maintenance.

The original project developer's contributions and MIT license are acknowledged.

## Third-Party Projects

- NoMount:
  https://github.com/maxsteeel/nomount

- Apk Protection Patch:
  https://gitlab.com/mods-center/Apk-Protection-Patch

- HyperOS Rust Launcher Mod:
  https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod

All third-party projects belong to their respective developers.

## Updates

Update information:

https://raw.githubusercontent.com/zaitxcode/System-Launcher-Rodin-Global/main/update.json

GitHub Releases:

https://github.com/zaitxcode/System-Launcher-Rodin-Global/releases

## Disclaimer

This is an independent community project.

It is not affiliated with, endorsed by, or supported by Xiaomi or POCO.

HyperOS, MIUI and POCO are trademarks of their respective owners.

Xiaomi applications and proprietary components remain the property of Xiaomi and their respective licensors.

Use this modification at your own risk.

The original project's MIT license is retained.
