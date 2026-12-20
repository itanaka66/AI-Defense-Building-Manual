# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 8 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the recovery API to production
# Changes: replaces recovery.py (root:ai-defense, 640)

install -o root -g ai-defense -m 640 /var/tmp/recovery.production.py /opt/ai-defense-manager/app/api/recovery.py
