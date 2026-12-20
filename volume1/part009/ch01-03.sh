# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 1: Confirming the Stop and the First Cause
# Section: 1.3 Adding a Read ACL to alerts.json
# Run on: security-core VM 220 (root)
# Script 3 of chapter 1 in this part

setfacl -m u:wazuh-collector:r-- \
  /var/ossec/logs/alerts/alerts.json

echo "=== UPDATED FILE ACL ==="
getfacl -p /var/ossec/logs/alerts/alerts.json

echo
echo "=== READ TEST ==="
runuser -u wazuh-collector -- \
  test -r /var/ossec/logs/alerts/alerts.json
echo "read_test_exit_code=$?"
