# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 8 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the verified API token management module to production
# Changes: replaces production's api_tokens.py

install -o root -g ai-defense -m 640 /var/tmp/api_tokens.production.py /opt/ai-defense-manager/app/services/api_tokens.py
