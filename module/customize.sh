SKIPUNZIP=0

if [ "$ARCH" != "arm" ]; then
  abort "! This device is expected to be 32-bit arm (vendor), got: $ARCH"
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/vendor/bin/hw/android.hardware.bluetooth-service.mediatek" 0 2000 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755

ui_print "- Patched Bluetooth HAL: ice, LOS 22.2 (arm32)"
ui_print "- Workaround: spurious LE_CREATE_CONNECTION (0x200D) Command Complete"
ui_print "- Property ro.vendor.bluetooth.workaround.spurious_le_create_connection=1 is set by this module"
ui_print "- Reboot required. Bluetooth must be toggled once after boot."
