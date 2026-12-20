# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.2 The Approval API
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production approval API
# Changes: creates 1 backup file

test ! -e /opt/ai-defense-manager/app/api/approvals.py.pre-shadow-rollout && cp -a /opt/ai-defense-manager/app/api/approvals.py /opt/ai-defense-manager/app/api/approvals.py.pre-shadow-rollout && echo "Backup created"
