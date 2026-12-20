# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 1: Improving Shutdown Handling
# Section: 1.4 Checking the Difference from Production
# Run on: security-core VM 220 (root)
# Script 9 of chapter 1 in this part

echo "=== PRODUCTION SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST SHA256 ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== DIFF SUMMARY ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-hardening-test.py \
  | diffstat 2>/dev/null || true

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p NRestarts
