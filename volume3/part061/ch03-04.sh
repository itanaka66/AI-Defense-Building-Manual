# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 3: Setting the Size Limit
# Section: 3.4 Restarting journald
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== VM230: RESTART JOURNALD TO APPLY RETENTION CONFIGURATION ====="

echo
echo "--- 1. Restart journald ---"
systemctl restart systemd-journald.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_STATUS=$RESTART_STATUS"

echo
echo "--- 2. Service runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p Result

echo
echo "--- 3. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)='

echo
echo "--- 4. Journal availability and usage ---"
journalctl --disk-usage
journalctl -n 3 --no-pager -o short-iso

echo
echo "--- 5. Filesystem free space ---"
df -h /var/log/journal

echo
echo "CONFIGURATION_APPLY_ATTEMPTED=YES"
echo "JOURNAL_VACUUMED=NO"
