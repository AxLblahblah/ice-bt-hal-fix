SKIPUNZIP=0

TARGET=/vendor/bin/hw/android.hardware.bluetooth-service.mediatek

# The patched build is arm32; refuse to install on a 64-bit HAL by checking
# the ELF class of the binary already on the device (byte 4: 01 = 32-bit).
if [ "$(dd if=$TARGET bs=1 skip=4 count=1 2>/dev/null | od -An -tx1 | tr -d ' \n')" != "01" ]; then
  abort "! Device BT HAL at $TARGET is not 32-bit arm; this module build does not match"
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/vendor/bin/hw/android.hardware.bluetooth-service.mediatek" 0 2000 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755

ui_print "- Patched Bluetooth HAL: ice, LOS 22.2 (arm32)"
ui_print "- Workaround: spurious LE_CREATE_CONNECTION (0x200D) Command Complete"
ui_print "- If enabled, the replacement binary is 192364 bytes; the stock one is 30692."
ui_print "- Verify after reboot with: ls -la $TARGET"
ui_print "- Reboot required. Bluetooth must be toggled once after boot."
