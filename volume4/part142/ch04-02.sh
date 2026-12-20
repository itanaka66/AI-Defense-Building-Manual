# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a working copy of the approval tests for editing
# Changes: staging file in /var/tmp only

cp -a /opt/ai-defense-manager/tests/test_action_approval.py /var/tmp/test_action_approval.principal.py
