# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.1 Checking the Diff and the Caller
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

echo "=== PRODUCTION SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST CANDIDATE SHA256 ==="
sha256sum /tmp/wazuh-collector-rotation-test.py

echo
echo "=== CODE DIFF ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-rotation-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
