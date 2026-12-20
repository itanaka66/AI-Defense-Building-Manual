# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 4: Failure-Case Tests Using run()
# Section: 4.1 When stat() Fails
# Run on: security-core VM 220 (root)
# Script 3 of chapter 4 in this part

echo "=== PRODUCTION COLLECTOR SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== RESTART COUNT ==="
systemctl show wazuh-collector.service -p NRestarts --value
