# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 16 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the argument order of principal ID and reason
# Changes: none

sed -n '256,283p' /var/tmp/test_action_approval_principal.py
