# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 11 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the fixed Recovery API test
# Changes: none

/var/tmp/aidm-test-venv/bin/python -m py_compile /var/tmp/test_recovery_api_principal.py
