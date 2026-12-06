echo "===== SCSI DEVICE IDENTITY ====="
cat /sys/block/sda/device/vendor 2>/dev/null
cat /sys/block/sda/device/model 2>/dev/null
cat /sys/block/sda/device/rev 2>/dev/null

echo
echo "===== SCSI DEVICE STATE ====="
cat /sys/block/sda/device/state 2>/dev/null
cat /sys/block/sda/ro 2>/dev/null

echo
echo "===== BLOCK DEVICE STATISTICS ====="
cat /sys/block/sda/stat

echo
echo "===== DEVICE ERROR COUNTERS ====="
for f in /sys/block/sda/device/timeout /sys/block/sda/device/iorequest_cnt /sys/block/sda/device/ioerr_cnt; do
  if [ -r "$f" ]; then
    printf '%s=' "$f"
    cat "$f"
  fi
done

echo
echo "===== DEVICE DIAGNOSTICS COMPLETE ====="
