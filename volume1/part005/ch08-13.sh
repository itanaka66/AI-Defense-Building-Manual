# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.6 Stopping the Automatic Restarts
# Run on: security-core VM 220 (root)
# Script 13 of chapter 8 in this part

sudo bash -c '
echo "=== ALERT DIRECTORY PERMISSIONS ==="
namei -l /var/ossec/logs/alerts
getfacl -p /var/ossec/logs/alerts
echo
echo "=== ALERT FILE PERMISSIONS ==="
stat -c "%n | %U:%G | %a | %s bytes" /var/ossec/logs/alerts/alerts.json
getfacl -p /var/ossec/logs/alerts/alerts.json
echo
echo "=== INODE SEARCH FUNCTION ==="
sed -n "290,375p" /usr/local/lib/wazuh-collector/collector.py
echo
echo "=== SYSTEMD ACCESS RULES ==="
systemctl cat wazuh-collector
'
