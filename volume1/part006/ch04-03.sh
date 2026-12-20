# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 4: The Structure of an Actual Rotation
# Section: 4.3 Can the Collector See It?
# Run on: security-core VM 220 (root)
# Script 3 of chapter 4 in this part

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
