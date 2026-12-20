# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 9: Exception Handling for File Operations and Final Checks
# Section: 9.5 Checking the Production State
# Run on: security-core VM 220 (root)
# Script 10 of chapter 9 in this part

echo "=== SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== RESTART COUNT ==="
systemctl show wazuh-collector.service -p NRestarts

echo
echo "=== PRODUCTION SCRIPT HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
