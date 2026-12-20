# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.1 The Approval Service
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the function definitions of the approval service
# Changes: none

grep -n -A 18 '^def decide_action' /opt/ai-defense-manager/app/services/action_approval.py
