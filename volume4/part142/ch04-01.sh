# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.1 The Current State
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before updating the approval tests
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/tests/test_action_approval.py.pre-principal && cp -a /opt/ai-defense-manager/tests/test_action_approval.py /opt/ai-defense-manager/tests/test_action_approval.py.pre-principal && echo "Backup created"
