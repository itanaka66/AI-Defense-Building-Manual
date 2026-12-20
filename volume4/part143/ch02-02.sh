# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 2: The Action Approval Test
# Section: 2.1 Comparing with the Principal-Aware Test
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the structure of the old test and its overlap with the principal-aware test
# Changes: none

grep -n '^    def test_' /opt/ai-defense-manager/tests/test_action_approval.py /opt/ai-defense-manager/tests/test_action_approval_principal.py
