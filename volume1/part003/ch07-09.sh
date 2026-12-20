# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.4 Confirming That Access Is Read-Only
# Run on: security-core VM 220 (root)
# Script 9 of chapter 7 in this part

echo "===== COLLECTOR ACCOUNT ====="
id wazuh-collector

echo
echo "===== DIRECTORY ACL ====="
getfacl -p /var/ossec
getfacl -p /var/ossec/logs
getfacl -p /var/ossec/logs/alerts

echo
echo "===== PATH ACCESS ====="
namei -l /var/ossec/logs/alerts/alerts.json
