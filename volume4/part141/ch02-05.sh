# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.1 The Approval Service
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow approval service
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/services/action_approval.py /var/tmp/action_approval.production.py
