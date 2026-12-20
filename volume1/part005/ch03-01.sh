# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 3: Exception Handling for stat()
# Section: 3.1 The Problem
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

echo "=== PRODUCTION SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST SHA256 ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p NRestarts
