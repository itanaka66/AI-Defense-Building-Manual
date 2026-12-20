# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.1 Checking the Current Permissions
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

echo "===== ALERT FILE ACL ====="
getfacl -p /var/ossec/logs/alerts/alerts.json

echo
echo "===== PARENT DIRECTORY ACL ====="
getfacl -p /var/ossec/logs

echo
echo "===== ALERT DIRECTORY ACL ====="
getfacl -p /var/ossec/logs/alerts
