# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 6: Authentication
# Run on: VM 230
# Script 2 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the shadow authentication dependencies
# Changes: none (read-only)

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py
