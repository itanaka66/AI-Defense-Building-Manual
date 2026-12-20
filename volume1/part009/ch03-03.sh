# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 3: Recovery Plan and Preparation
# Section: 3.4 Adding a Read ACL to the 19th's File
# Run on: security-core VM 220 (root)
# Script 3 of chapter 3 in this part

echo "=== ARCHIVE READ ACCESS ==="
if runuser -u wazuh-collector -- test -r \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz; then
  echo "archive_readable=YES"
else
  echo "archive_readable=NO"
fi

echo
echo "=== ARCHIVE METADATA ==="
stat -c 'owner=%U group=%G mode=%a size=%s inode=%i' \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz
