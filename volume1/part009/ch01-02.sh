# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 1: Confirming the Stop and the First Cause
# Section: 1.2 Checking the Permissions
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

echo "=== OSSEC DIRECTORY ACL ==="
getfacl -p /var/ossec

echo
echo "=== LOGS DIRECTORY ACL ==="
getfacl -p /var/ossec/logs

echo
echo "=== SYSTEMD SECURITY SETTINGS ==="
systemctl show wazuh-collector \
  -p ProtectSystem -p ProtectHome -p PrivateUsers \
  -p ReadOnlyPaths -p InaccessiblePaths
