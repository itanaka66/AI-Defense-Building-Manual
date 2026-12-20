# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 3: Tests for Invalid Principal ID Values
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-run the invalid principal ID value tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens.TestApiTokens.test_issue_rejects_invalid_principal_ids -v
