echo "===== BOOT -3: FINAL EVENTS ====="
journalctl -b -3 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT -2: FINAL EVENTS ====="
journalctl -b -2 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT END REVIEW COMPLETE ====="
