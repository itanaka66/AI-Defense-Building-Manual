# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 2: The Action Approval Test
# Section: 2.1 Comparing with the Principal-Aware Test
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware test to the standard file
# Changes: test file only. The old-version backup is kept

install -o root -g root -m 644 /opt/ai-defense-manager/tests/test_action_approval_principal.py /opt/ai-defense-manager/tests/test_action_approval.py
