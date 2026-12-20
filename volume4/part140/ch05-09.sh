# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 9 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the applied result, owner and permissions in production
# Changes: none (read-only)

cmp /var/tmp/api_tokens.production.py /opt/ai-defense-manager/app/services/api_tokens.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/services/api_tokens.py
