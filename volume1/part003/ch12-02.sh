# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.1 Enabling Automatic Start
# Run on: security-core VM 220 (root)
# Script 2 of chapter 12 in this part

echo "===== SERVICE STATUS ====="
systemctl status wazuh-collector.service --no-pager -l

echo
echo "===== ENABLED STATUS ====="
systemctl is-enabled wazuh-collector.service

echo
echo "===== RESTART COUNT ====="
systemctl show wazuh-collector.service -p NRestarts
