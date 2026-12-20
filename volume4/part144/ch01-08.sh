# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 8 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: locate the argument line to update
# Changes: none

grep -n -E '^[[:space:]]*True,|resolve\.assert_called_once_with|resolve\.call_args' /var/tmp/test_recovery_api_principal.py
