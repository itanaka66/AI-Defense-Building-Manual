# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 3: A Size Limit per Line
# Section: 3.1 Checking the Reading Code
# Run on: security-core VM 220 (root)
# Script 3 of chapter 3 in this part

grep -nE '^(POLL_INTERVAL|def process_line|def run)' \
  /tmp/wazuh-collector-hardening-test.py
