# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 5 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the shadow API token management module
# Changes: creates 1 file in /var/tmp

cp /var/tmp/ai-defense-manager-shadow/app/services/api_tokens.py /var/tmp/api_tokens.production.py
