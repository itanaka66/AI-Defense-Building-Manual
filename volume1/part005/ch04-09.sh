# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 4: Failure-Case Tests Using run()
# Section: 4.3 When the New File Cannot Be Opened
# Run on: security-core VM 220 (root)
# Script 9 of chapter 4 in this part

echo "=== TEST SCRIPT ==="
python3 -m py_compile /tmp/wazuh-collector-hardening-test.py \
  && echo "TEST PY_COMPILE: PASS"

echo
echo "=== PRODUCTION SCRIPT SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== PRODUCTION RESTART COUNT ==="
systemctl show wazuh-collector.service -p NRestarts --value
