# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.5 Checking the Test Version and the Production State
# Run on: security-core VM 220 (root)
# Script 16 of chapter 6 in this part

echo "=== PRODUCTION COLLECTOR ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST COLLECTOR ==="
sha256sum /tmp/wazuh-collector-hardening-test.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== PRODUCTION STATE ==="
stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /var/lib/wazuh-collector/state.json
