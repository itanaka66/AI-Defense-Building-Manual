# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 3: The Token Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: stage the principal-aware test as a separate file
# Changes: /var/tmp only

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py /var/tmp/test_api_tokens_principal.py
