# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 4: Log Management as a Whole
# Section: 4.4 rsyslog
# Run on: VM 230
# Script 6 of chapter 4 in this part

echo "===== VM230: RSYSLOG RUNTIME HEALTH AUDIT ====="

echo
echo "--- 1. Rsyslog service state ---"
systemctl show rsyslog.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 2. Rsyslog process identity ---"
ps -o pid,ppid,user,group,comm -C rsyslogd

echo
echo "--- 3. Rsyslog configuration validation ---"
rsyslogd -N1

echo
echo "--- 4. Journald forwarding configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*ForwardToSyslog=' || true

echo
echo "--- 5. Rsyslog routing configuration ---"
grep -RInE \
  'auth,authpriv|syslog|/var/log/auth.log|ForwardToSyslog' \
  /etc/rsyslog.conf /etc/rsyslog.d \
  2>/dev/null || true

echo
echo "--- 6. Recent rsyslog service errors ---"
journalctl -u rsyslog.service \
  -p err --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso

echo
echo "--- 7. Recent log file modification times ---"
stat -c '%y %s %n' \
  /var/log/syslog /var/log/auth.log

echo
echo "LOG_FILES_MODIFIED=NO"
echo "RSYSLOG_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
