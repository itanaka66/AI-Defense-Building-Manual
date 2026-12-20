# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow recovery API
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/api/recovery.py /var/tmp/recovery.production.py
