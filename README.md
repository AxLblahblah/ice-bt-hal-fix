# ice Bluetooth HAL fix (Magisk module)

Fixes the `com.android.bluetooth` crash-loop when pairing a Bluetooth device on
**Redmi A1/A1+ / POCO C50 (ice)** running **LineageOS 22.2**.

## Root cause

The MediaTek connsys controller intermittently answers the HCI
`LE_CREATE_CONNECTION (0x200D)` command — a *status* command per the BT core
spec — with a **Command Complete** event. The Android 15 GD HCI layer treats
the unexpected event as fatal and aborts the Bluetooth process the moment a
pairing starts:

```
Abort message: 'system/gd/hci/hci_layer.cc:261 handle_command_response:
    LE_CREATE_CONNECTION(0x200d) was not expecting complete event'
```

Android then restarts `com.android.bluetooth`; because the controller was left
in a bad state, re-initialization fails too
(`initializationComplete: status == AidlStatus::SUCCESS`) and Bluetooth flips
off and on.

## Fix

A property-gated `FirmwareWorkarounds` filter inside the MTK AIDL HAL
(`android.hardware.bluetooth-service.mediatek`), following the established
LineageOS `android_hardware_mediatek` workaround pattern
(`ro.vendor.bluetooth.workaround.*`):

- tracks host-originated `LE_CREATE_CONNECTION` commands and whether their
  Command Status was already forwarded (state cleared on `HCI_Reset`);
- a Command Complete for `0x200D` while the stack still waits for the command
  status is **rewritten into a spec-compliant Command Status** with the same
  status byte;
- any other (stale or controller-synthesized) Command Complete for `0x200D` is
  **dropped** before it can reach the stack.

This is the same class of fix used for other MTK firmware quirks (spurious
`LE_SET_ADVERTISING_ENABLE` completes, sniff subrating, erroneous data
reporting).

## What the module does

- sets `ro.vendor.bluetooth.workaround.spurious_le_create_connection=1`
  (`system.prop` + `post-fs-data.sh`);
- sets `bluetooth.profile.*.enabled=true` for the classic profiles (A2DP,
  AVRCP, HFP, HID, OPP, PBAP, MAP, battery service). Android 15's Bluetooth
  module defaults **all** of these to disabled; without them devices bond but
  never connect (`A2dpService: getA2dpService(): service is null`);
- replaces `/vendor/bin/hw/android.hardware.bluetooth-service.mediatek` with a
  patched build (magic mount, no modification of the vendor partition).

The binary is built in GitHub Actions from the ROM's actual HAL sources
([Jagatg/android_hardware_mediatek @17.0](https://github.com/Jagatg/android_hardware_mediatek/tree/17.0),
pinned) plus
[LineageOS/android_hardware_interfaces @lineage-22.2](https://github.com/LineageOS/android_hardware_interfaces/tree/lineage-22.2)
for the HCI protocol helpers and the frozen `android.hardware.bluetooth` AIDL
interface, using the Android NDK (arm32).

## Install

1. Flash the `ice-bt-hal-fix.zip` in the Magisk app (or recovery).
2. Reboot.
3. Toggle Bluetooth once, then pair.

To revert: remove the module in Magisk and reboot.

## Build locally

```sh
./build.sh          # downloads NDK + aidl + pinned sources into .build/, runs tests, packages out/ice-bt-hal-fix.zip
```

## ROM (source) fix

- Device tree: enable the property in `vendor.prop`
  ([PR](https://github.com/AxLblahblah/android_device_xiaomi_ice/pull/1)).
- HAL: apply `patches/0001-bluetooth-Filter-spurious-LE_CREATE_CONNECTION-Comma.patch`
  to `android_hardware_mediatek` and rebuild the ROM.
