# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.3 Adding It to the Production Tests
# Run on: VM 230
# Script 27 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal-aware approval tests to the production tests
# Changes: only creates tests/test_action_approval_principal.py

install -o root -g root -m 644 /var/tmp/test_action_approval_principal.py /opt/ai-defense-manager/tests/test_action_approval_principal.py
