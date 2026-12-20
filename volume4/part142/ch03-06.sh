# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 3: The Token Tests
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal-aware test
# Changes: only tests/test_api_tokens_principal.py

install -o root -g root -m 644 /var/tmp/test_api_tokens_principal.py /opt/ai-defense-manager/tests/test_api_tokens_principal.py
