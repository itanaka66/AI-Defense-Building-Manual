# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 6 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the expected ALLOWED_SCOPES
# Changes: staging file in /var/tmp only

sed -i 's/frozenset({"read", "analyze", "approve", "recovery"})/frozenset({"read", "analyze", "approve", "recovery", "verify", "execute"})/' /var/tmp/test_action_approval.principal.py
