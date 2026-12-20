# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 5: The Token Service
# Run on: VM 230
# Script 1 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where API token initialization is called
# Changes: none (read-only)

grep -n 'initialize_api_token_store' /opt/ai-defense-manager/app/main.py /opt/ai-defense-manager/app/services/api_tokens.py
