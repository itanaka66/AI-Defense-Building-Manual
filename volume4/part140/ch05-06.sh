# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 6 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the staging copy matches exactly
# Changes: none (read-only)

cmp /var/tmp/ai-defense-manager-shadow/app/services/api_tokens.py /var/tmp/api_tokens.production.py && echo "Staging copy verified"
