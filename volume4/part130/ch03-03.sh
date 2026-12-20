# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 3: Authentication and Tokens
# Section: 3.2 Removing TOKEN_ID from the CLI
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the shadow CLI displays TOKEN_ID
# Changes: none

grep -n -C 3 'TOKEN_ID' /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
