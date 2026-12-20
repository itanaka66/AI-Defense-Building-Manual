# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 3: Exception Handling for stat()
# Section: 3.1 The Problem
# Run on: security-core VM 220 (root)
# Script 2 of chapter 3 in this part

grep -n -B 3 -A 8 'ALERT_FILE.stat()' \
  /tmp/wazuh-collector-hardening-test.py
