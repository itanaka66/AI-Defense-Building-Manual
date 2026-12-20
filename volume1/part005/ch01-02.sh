# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 1: Improving Shutdown Handling
# Section: 1.1 The Problem
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

grep -n -A35 -B10 'finally:' \
  /tmp/wazuh-collector-hardening-test.py
