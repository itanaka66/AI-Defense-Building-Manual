# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 12 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: find the exact line number of the malformed-token mock
# Changes: none

grep -n 'authenticate_token.*return_value=' /var/tmp/test_recovery_api_principal.py
