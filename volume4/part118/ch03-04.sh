# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 3: Trying It in the Same Form as Production
# Section: 3.3 A Token with a Principal ID
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all shadow API token and authentication tests
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens \
  tests.test_api_auth -v
