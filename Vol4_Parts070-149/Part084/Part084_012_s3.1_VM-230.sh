echo "===== JOURNALD EVENTS: 06:35-07:30 UTC ====="
journalctl -u systemd-journald \
  --since "2026-11-24 06:35:00 UTC" \
  --until "2026-11-24 07:30:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== JOURNALD EVENTS: 20:50-21:15 UTC ====="
journalctl -u systemd-journald \
  --since "2026-11-24 20:50:00 UTC" \
  --until "2026-11-24 21:15:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== EVENT REVIEW COMPLETE ====="
