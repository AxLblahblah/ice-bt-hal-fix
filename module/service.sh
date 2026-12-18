MODDIR=${0%/*}

(
  until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 2
  done
  sleep 10

  # If the HAL is not running (e.g. it exited before the workaround property
  # was visible), set the property again and start it once.
  if ! pgrep -f android.hardware.bluetooth-service.mediatek >/dev/null 2>&1; then
    resetprop ro.vendor.bluetooth.workaround.spurious_le_create_connection 1
    start vendor.bluetooth-default.mediatek
    echo "$(date) started vendor.bluetooth-default.mediatek" >> "$MODDIR/fix.log"
  fi
) &
