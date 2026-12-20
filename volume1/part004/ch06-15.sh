# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.5 Checking the Test Version and the Production State
# Run on: security-core VM 220 (root)
# Script 15 of chapter 6 in this part

python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
  && echo "PYTHON COMPILE: PASS"

sha256sum /tmp/wazuh-collector-hardening-test.py

stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /tmp/wazuh-collector-hardening-test.py
