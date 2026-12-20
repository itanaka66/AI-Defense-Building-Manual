# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 3: Authentication and Tokens
# Section: 3.2 Removing TOKEN_ID from the CLI
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the result of removing the TOKEN_ID display
# Changes: none

grep -n -C 2 -E 'TOKEN_ID|TOKEN_ISSUED|NAME=|PRINCIPAL_ID' /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
