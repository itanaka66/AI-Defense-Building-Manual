# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 2: Authentication Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all shadow API authentication tests
# Changes: none (temporary test DB and mocks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_auth tests.test_api_tokens -v
