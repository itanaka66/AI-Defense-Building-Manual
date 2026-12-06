echo "===== 1. RECORDED BOOT HISTORY ====="
journalctl --list-boots --no-pager

echo
echo "===== 2. SYSTEM BOOT / SHUTDOWN HISTORY ====="
last -xF 2>/dev/null | head -80

echo
echo "===== 3. JOURNALD EVENTS AROUND FIRST FAILURES ====="
journalctl --since "2026-11-24 06:30:00 UTC" \
  --until "2026-11-24 07:35:00 UTC" \
  -u systemd-journald.service --no-pager -o short-iso

echo
echo "===== 4. SYSTEM SHUTDOWN / REBOOT / STORAGE EVENTS ====="
journalctl --since "2026-11-23 00:00:00 UTC" \
  --until "2026-11-27 00:00:00 UTC" \
  --no-pager -o short-iso |
  grep -Ei 'systemd-shutdown|reboot|power.?off|shutdown|watchdog|unclean|I/O error|buffer I/O|EXT4-fs error|journal aborted|corrupt|reset' |
  tail -160 || true

echo
echo "===== 5. JOURNALD START COUNTERS ====="
systemctl show systemd-journald.service \
  -p ActiveEnterTimestamp -p ExecMainStartTimestamp \
  -p MainPID -p NRestarts -p Result

echo
echo "===== 6. READ-ONLY INVESTIGATION COMPLETE ====="
