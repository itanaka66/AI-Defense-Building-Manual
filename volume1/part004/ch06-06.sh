# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.3 Fixing the Control-Character Filter
# Run on: security-core VM 220 (root)
# Script 6 of chapter 6 in this part

grep -n -A 12 -B 3 'def safe_text' \
  /tmp/wazuh-collector-hardening-test.py
