# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.5 Checking the Diff and Production
# Run on: security-core VM 220 (root)
# Script 6 of chapter 11 in this part

echo "=== TEST COPY DIFF ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-step330-test.py

echo
echo "=== PRODUCTION SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST COPY SHA256 ==="
sha256sum /tmp/wazuh-collector-step330-test.py

echo
echo "=== PRODUCTION SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
