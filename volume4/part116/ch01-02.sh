# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 1: The DB Migration of the Execution Records
# Section: 1.2 Migration Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the execution migration tests alone
# Changes: none (in-memory test DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionStateMigration -v
