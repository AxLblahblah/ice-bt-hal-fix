#!/system/bin/sh
MODDIR=${0%/*}
TARGET=/vendor/bin/hw/android.hardware.bluetooth-service.mediatek
PATCHED=$MODDIR/vendor/bin/hw/android.hardware.bluetooth-service.mediatek

# Must be visible before the HAL process starts.
resetprop ro.vendor.bluetooth.workaround.spurious_le_create_connection 1

# Belt-and-braces: bind-mount the patched HAL even if the module's vendor/
# magic mount did not cover it (e.g. KernelSU/APatch or older Magisk quirks).
if [ -f "$PATCHED" ] && ! grep -qF "$TARGET" /proc/mounts; then
  mount -o bind "$PATCHED" "$TARGET" 2>/dev/null \
    && echo "$(date) bind-mounted patched BT HAL" >> "$MODDIR/fix.log"
fi
