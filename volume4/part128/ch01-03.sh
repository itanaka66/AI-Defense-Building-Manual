# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 1: File Protection in the Token CLI
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-verify the 5 tests added to the shadow
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_token_file_security -v
