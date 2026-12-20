# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 9: How Rotation Works and the Restart History
# Section: 9.4 Final Check of the ACLs
# Run on: security-core VM 220 (root)
# Script 8 of chapter 9 in this part

echo "=== ALERT DIRECTORY ACL ==="
getfacl -p /var/ossec/logs/alerts

echo
echo "=== YEAR DIRECTORY ACL ==="
getfacl -p /var/ossec/logs/alerts/2026

echo
echo "=== MONTH DIRECTORY ACL ==="
getfacl -p /var/ossec/logs/alerts/2026/Nov

echo
echo "=== COLLECTOR USER ACCESS ==="
sudo -u wazuh-collector test -r /var/ossec/logs/alerts \
  && echo "PASS: directory readable" \
  || echo "FAIL: directory unreadable"

sudo -u wazuh-collector test -x /var/ossec/logs/alerts \
  && echo "PASS: directory searchable" \
  || echo "FAIL: directory not searchable"
