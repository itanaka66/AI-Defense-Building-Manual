# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 1: The Recovery API
# Run on: VM 230
# Script 9 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm exact match and permissions of the production placement
# Changes: none

cmp /opt/ai-defense-manager/app/api/recovery.py /var/tmp/recovery.production.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/api/recovery.py
