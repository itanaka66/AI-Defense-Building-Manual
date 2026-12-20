# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 9: Fixing the Startup Processing
# Section: 9.5 Placing the Candidate File and Checking as the Service User
# Run on: security-core VM 220 (root)
# Script 8 of chapter 9 in this part

set -e

install -o root -g root -m 755 \
  /tmp/wazuh-collector-hardening-test.py \
  /usr/local/lib/wazuh-collector/collector.py.candidate

python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py.candidate

echo "=== HASH VERIFICATION ==="
sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /usr/local/lib/wazuh-collector/collector.py.candidate

echo "=== FILE PERMISSIONS ==="
stat -c '%n | %U:%G | %a | %s bytes' \
  /usr/local/lib/wazuh-collector/collector.py.candidate
