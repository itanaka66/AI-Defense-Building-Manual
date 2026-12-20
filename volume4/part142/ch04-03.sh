# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal column to the unit test DB
# Changes: staging file in /var/tmp only

sed -i '/^[[:space:]]*reason TEXT$/a\                actor_principal_id TEXT' /var/tmp/test_action_approval.principal.py
