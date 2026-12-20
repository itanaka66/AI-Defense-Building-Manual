# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 1: File Protection in the Token CLI
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the API token CLI tests together
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens_cli tests.test_api_token_file_security -v
