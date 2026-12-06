echo "=== SEARCH OLD INODE UNDER WAZUH LOGS ==="
find /var/ossec/logs -xdev -inum 5409146 \
  -printf 'inode=%i size=%s owner=%u:%g path=%p\n' 2>&1

echo
echo "=== CURRENT ALERT FILE LINK INFORMATION ==="
stat -c 'path=%n inode=%i links=%h size=%s mtime=%y' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-20.json

echo
echo "=== STATE FILE TIMESTAMPS ==="
stat -c 'owner=%U:%G mode=%a size=%s mtime=%y ctime=%z' \
  /var/lib/wazuh-collector/state.json

echo
echo "=== COLLECTOR ROTATION HISTORY ==="
journalctl -u wazuh-collector --since "2026-11-19 00:00:00" \
  --no-pager -o cat \
  | grep -Ei 'rotat|inode|resume|offset|initial start|previous alert|cannot be located' \
  | tail -60
