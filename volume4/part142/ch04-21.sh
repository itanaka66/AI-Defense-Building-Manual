# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 21 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the indentation of the added authentication mock
# Changes: none

sed -n '281,293p' /var/tmp/test_action_approval_principal.py
