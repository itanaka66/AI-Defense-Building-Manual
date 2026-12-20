# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 1: Fixing require_identity()
# Section: 1.2 Returning 401
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: integrated regression check of API authentication and token management
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth \
  tests.test_api_tokens -v
