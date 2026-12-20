# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 3: Authentication and Tokens
# Section: 3.2 Removing TOKEN_ID from the CLI
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: remove the display of TOKEN_ID from the shadow CLI
# Changes: only the shadow's app/cli/api_tokens.py

sed -i '/print("TOKEN_ID=", token_id)/d; s/"TOKEN_ID={token_id} NAME={name!r} "/"NAME={name!r} "/' /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
