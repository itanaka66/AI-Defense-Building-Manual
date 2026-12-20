# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 3: Authentication and Tokens
# Section: 3.2 Removing TOKEN_ID from the CLI
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the Python syntax of the shadow CLI
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/cli/api_tokens.py
