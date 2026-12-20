# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.1 The Problem
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

grep -n -B8 -A28 \
  'new_handle = ALERT_FILE.open' \
  /tmp/wazuh-collector-hardening-test.py
