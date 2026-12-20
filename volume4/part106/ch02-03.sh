# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 2: Adding executor_principal_id
# Section: 2.1 The Migration
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution schema migration tests
# Purpose: regression check of the fixed migration
# Tests only: production DB, shadow live DB and production services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionStateMigration -v
