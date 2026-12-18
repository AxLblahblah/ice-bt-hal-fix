# Set before any service starts; the patched HAL reads it at startup.
# (Also set in system.prop; this is a belt-and-braces fallback.)
resetprop ro.vendor.bluetooth.workaround.spurious_le_create_connection 1
