# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 4: Always Closing SQLite Connections
# Section: 4.2 Tests
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the SQLite connection close tests alone
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens.TestApiTokens.test_connection_closes_on_success_and_exception -v
