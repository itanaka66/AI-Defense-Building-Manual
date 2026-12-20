# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 2: The Execution Gateway
# Section: 2.2 Tests of the Type Check
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify all execution gateway tests including the invalid-type boundary tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_execution_gateway
