# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 2: The Execution Gateway
# Section: 2.1 Adding the Type Check to the Common Validation
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression test for the change to the common validation
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_execution_gateway \
  tests.test_dry_run_service
