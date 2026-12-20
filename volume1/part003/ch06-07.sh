# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 6: Checking the Collector's Runtime Environment
# Section: 6.5 Checking Whether ACLs Can Be Used
# Run on: security-core VM 220 (root)
# Script 7 of chapter 6 in this part

echo "===== ACL UTILITIES ====="
command -v getfacl || true
command -v setfacl || true

echo
echo "===== FILESYSTEM ====="
findmnt -T /var/ossec/logs/alerts/alerts.json \
  -o TARGET,FSTYPE,OPTIONS

echo
echo "===== CURRENT ACL ====="
if command -v getfacl >/dev/null 2>&1; then
    getfacl -p /var/ossec/logs
    getfacl -p /var/ossec/logs/alerts
    getfacl -p /var/ossec/logs/alerts/alerts.json
fi
