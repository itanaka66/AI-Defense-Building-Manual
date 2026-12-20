# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 1: Guaranteeing No Duplicates
# Section: 1.5 Testing Duplicate Handling on the Collector Side
# Run on: security-core VM 220 (root)
# Script 7 of chapter 1 in this part

grep -n -A100 -B20 'def process_line' \
  /tmp/wazuh-collector-hardening-test.py
