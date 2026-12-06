echo "=== COLLECTOR INODE SEARCH FUNCTION ==="
grep -n -A45 -B5 'def find_inode_file' \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== CURRENT JSON FILE LINK COUNT ==="
stat -c '%n | inode=%i | links=%h | owner=%U:%G | mode=%a' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== ARCHIVE DIRECTORY PERMISSIONS ==="
namei -l /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== ARCHIVE ACL ==="
getfacl -p \
  /var/ossec/logs/alerts/2026 \
  /var/ossec/logs/alerts/2026/Nov \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json
