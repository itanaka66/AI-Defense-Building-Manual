# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 9: How Rotation Works and the Restart History
# Section: 9.4 Final Check of the ACLs
# Run on: security-core VM 220 (root)
# Script 9 of chapter 9 in this part

echo "=== DEFAULT ACL ON ALERT ROOT ==="
getfacl -cp /var/ossec/logs/alerts \
  | grep '^default:'

echo
echo "=== EXISTING JSON FILE ACL ==="
getfacl -cp /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== COLLECTOR READ ACCESS TO CURRENT JSON ==="
sudo -u wazuh-collector test -r \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json \
  && echo "PASS: JSON readable" \
  || echo "FAIL: JSON unreadable"
