# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 2: The DB Wrappers
# Run on: VM 230
# Script 11 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: all of shadow tests.test_execution_gateway
# Purpose: regression check after adding the principal rejection tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v
