# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 1: File Protection in the Token CLI
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the file protection tests to the shadow
# Changes: one test file added to the shadow

cd /var/tmp/ai-defense-manager-shadow || exit 1
cp /var/tmp/test_api_token_file_security.py tests/test_api_token_file_security.py
cmp /var/tmp/test_api_token_file_security.py tests/test_api_token_file_security.py
