# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 10 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the SQL definition and Python syntax
# Changes: none

sed -n '34,46p' /var/tmp/test_action_approval_principal.py && /var/tmp/aidm-test-venv/bin/python -m py_compile /var/tmp/test_action_approval_principal.py
