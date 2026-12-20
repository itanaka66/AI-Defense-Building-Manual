# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 3: Authentication and Tokens
# Section: 3.3 Testing
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression tests of the API token CLI
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens_cli -v'
