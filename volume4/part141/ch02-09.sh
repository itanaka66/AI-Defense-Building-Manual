# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 2: The Approval Service and API
# Section: 2.2 The Approval API
# Run on: VM 230
# Script 9 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference of the approval API from production
# Changes: none

diff -u /opt/ai-defense-manager/app/api/approvals.py /var/tmp/approvals.production.py
