# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 14 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the fix to the malformed-token mock
# Changes: none

sed -n '64,69p' /var/tmp/test_recovery_api_principal.py
