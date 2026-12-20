# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.1 The Approval Service
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the approval service to production
# Changes: replaces action_approval.py (root:ai-defense, 640)

install -o root -g ai-defense -m 640 /var/tmp/action_approval.production.py /opt/ai-defense-manager/app/services/action_approval.py
