# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the decide helper for principals
# Changes: staging file in /var/tmp only

sed -i 's/return decide_action(self.proposal_id, decision, actor, reason)/return decide_action(self.proposal_id, decision, actor, "approval-operator", reason)/' /var/tmp/test_action_approval.principal.py
