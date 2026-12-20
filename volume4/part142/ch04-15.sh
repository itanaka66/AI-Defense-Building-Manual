# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 15 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the expected decide_action calls in the HTTP tests for principals
# Changes: staging file in /var/tmp only

sed -i '/self.proposal_id, "approved", self.token_id,/s/self.token_id,/self.token_id, "approval-operator",/' /var/tmp/test_action_approval_principal.py
