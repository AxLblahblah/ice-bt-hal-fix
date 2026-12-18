#!/system/bin/sh
MODDIR=${0%/*}
TARGET=/vendor/bin/hw/android.hardware.bluetooth-service.mediatek
PATCHED=$MODDIR/vendor/bin/hw/android.hardware.bluetooth-service.mediatek
LABEL=u:object_r:mtk_hal_bluetooth_exec:s0

# Must be visible before the HAL process starts.
resetprop ro.vendor.bluetooth.workaround.spurious_le_create_connection 1

# Belt-and-braces: bind-mount the patched HAL even if the module's vendor/
# magic mount did not cover it. The mount source keeps its own SELinux label,
# so relabel it to the vendor HAL label first or init's exec of the service
# will be denied.
if [ -f "$PATCHED" ] && ! grep -qF "$TARGET" /proc/mounts; then
  chcon "$LABEL" "$PATCHED" 2>/dev/null \
    || restorecon "$PATCHED" 2>/dev/null
  mount -o bind "$PATCHED" "$TARGET" 2>/dev/null \
    && echo "$(date) bind-mounted patched BT HAL" >> "$MODDIR/fix.log"
fi

# If the target is still the stock binary (magic mount missing AND bind mount
# failed), log it for diagnosis.
CURSIZE=$(stat -c %s "$TARGET" 2>/dev/null || echo 0)
if [ "$CURSIZE" != "192364" ] && [ "$CURSIZE" != "0" ]; then
  echo "$(date) WARNING: $TARGET is $CURSIZE bytes (patched build is 192364); replacement not applied" >> "$MODDIR/fix.log"
fi
