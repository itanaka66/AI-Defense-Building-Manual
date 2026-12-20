# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.1 The Approval Service
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production approval service
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/services/action_approval.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/services/action_approval.py /opt/ai-defense-manager/app/services/action_approval.py.pre-shadow-rollout && echo "Backup created"
