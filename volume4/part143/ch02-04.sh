# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 143 — Chapter 2: The Action Approval Test
# Section: 2.2 The Placement Check
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that the test files match and their permissions
# Changes: none

cmp /opt/ai-defense-manager/tests/test_action_approval_principal.py /opt/ai-defense-manager/tests/test_action_approval.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/tests/test_action_approval.py
