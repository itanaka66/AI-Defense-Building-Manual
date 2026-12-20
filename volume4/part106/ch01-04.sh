# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 1: A Common Authentication Dependency
# Section: 1.2 Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow authentication and execution verification API tests
# Purpose: check the API integration tests after the common authentication change
# Read-only: test runs only. No source, DB or production environment changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth \
  tests.test_execution_verification_api -v
