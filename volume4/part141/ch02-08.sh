# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.2 The Approval API
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow approval API
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/api/approvals.py /var/tmp/approvals.production.py
