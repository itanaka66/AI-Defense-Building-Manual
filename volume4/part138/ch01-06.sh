# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 1: Token CLI Audit and the Shadow DB
# Section: 1.3 Confirming the Policy with the Token Tests
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-check the SQL strings in the API token issue and revoke tests
# Changes: none (read-only)

sed -n '76,100p' /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py
sed -n '340,365p' /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py
