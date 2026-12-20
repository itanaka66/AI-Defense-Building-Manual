# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.1 The Problem
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

grep -n '^def safe_open_current_alert_file' \
  /tmp/wazuh-collector-hardening-test.py || true
