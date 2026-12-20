# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.2 The Approval API
# Run on: VM 230
# Script 11 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the approval API to production
# Changes: replaces approvals.py (root:ai-defense, 640)

install -o root -g ai-defense -m 640 /var/tmp/approvals.production.py /opt/ai-defense-manager/app/api/approvals.py
