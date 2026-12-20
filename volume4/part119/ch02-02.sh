# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 2: Tests for the Authorization Header
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the identity authentication header validation tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth.TestApiAuth.test_identity_dependency_rejects_malformed_authorization -v
