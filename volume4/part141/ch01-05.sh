# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the staging copy matches
# Changes: none

cmp /var/tmp/recovery.production.py /var/tmp/ai-defense-manager-shadow/app/api/recovery.py && echo "Staging copy verified"
