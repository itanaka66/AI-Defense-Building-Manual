# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 8: Overall Verification of the Test Version
# Section: 8.1 Safety on Import and the Production State
# Run on: security-core VM 220 (root)
# Script 2 of chapter 8 in this part

echo "=== PRODUCTION SCRIPT ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST SCRIPT ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== PRODUCTION FILE PERMISSIONS ==="
stat -c '%U:%G %a %s %n' \
  /usr/local/lib/wazuh-collector/collector.py
