# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 8 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: rename to a file name pytest can import correctly
# Changes: only the file name in /var/tmp

mv /var/tmp/test_action_approval.principal.py /var/tmp/test_action_approval_principal.py
