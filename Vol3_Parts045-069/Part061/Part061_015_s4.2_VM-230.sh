echo "===== VM230: JOURNAL RETENTION CAPACITY AUDIT ====="

echo
echo "--- 1. Journal file time ranges ---"
journalctl --file=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal \
  --no-pager -o short-iso -n 1

echo
echo "--- 2. Overall journal time range ---"
journalctl --no-pager -o short-iso --reverse -n 1
journalctl --no-pager -o short-iso -n 1

echo
echo "--- 3. Journal file inventory count ---"
find /var/log/journal -type f -name '*.journal*' | wc -l

echo
echo "--- 4. Filesystem inode capacity ---"
df -i /var/log/journal

echo
echo "--- 5. Journal retention settings ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|MaxRetentionSec|MaxFileSec)=' ||
  true

echo
echo "--- 6. Current journal usage ---"
journalctl --disk-usage

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
