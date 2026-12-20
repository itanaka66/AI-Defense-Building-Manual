# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 5 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fit the unknown proposal test to the current function signature
# Changes: staging file in /var/tmp only

sed -i 's/decide_action(str(uuid4()), "approved", "a" \* 32)/decide_action(str(uuid4()), "approved", "a" * 32, "approval-operator")/' /var/tmp/test_action_approval.principal.py
