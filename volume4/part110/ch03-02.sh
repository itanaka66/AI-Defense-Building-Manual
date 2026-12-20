# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.1 Basic Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the syntax and run the new token management tests
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_api_tokens.py || exit 1
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens -v
