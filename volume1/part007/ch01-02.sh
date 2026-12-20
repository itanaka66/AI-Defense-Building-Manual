# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 1: Deploying Read Position Validation to Production
# Section: 1.2 Checks Before Deploying
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

echo "=== PRODUCTION ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== BACKUP ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py.backup-before-recursive-rotation-20261119

echo
echo "=== TEST CANDIDATE ==="
sha256sum /tmp/wazuh-collector-step330-test.py

echo
echo "=== FILE PERMISSIONS ==="
stat -c '%n | %U:%G | %a | %s bytes' \
  /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-recursive-rotation-20261119 \
  /tmp/wazuh-collector-step330-test.py
