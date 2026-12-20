# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.1 The Approval Service
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the principal_id difference in decide_action
# Changes: none

diff -u /opt/ai-defense-manager/app/services/action_approval.py /var/tmp/ai-defense-manager-shadow/app/services/action_approval.py
