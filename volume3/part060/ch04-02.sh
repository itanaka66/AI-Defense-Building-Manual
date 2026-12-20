# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 4: Log Destinations and Permissions
# Section: 4.2 Journal Permissions and Retention
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== VM230: JOURNAL ACCESS AND RETENTION AUDIT ====="

echo
echo "--- 1. Journal disk usage ---"
journalctl --disk-usage

echo
echo "--- 2. Journal configuration ---"
grep -RInE \
  '^[[:space:]]*(Storage|Compress|Seal|SplitMode|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|MaxRetentionSec|MaxFileSec|ForwardToSyslog|ForwardToConsole)[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 3. Journal ACL and permissions ---"
namei -l /var/log/journal
getfacl -cp /var/log/journal 2>/dev/null || true

echo
echo "--- 4. Journal group members ---"
getent group systemd-journal

echo
echo "--- 5. Service account group membership ---"
id ai-defense

echo
echo "--- 6. Journal service status ---"
systemctl is-active systemd-journald.service

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
