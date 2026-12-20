# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.3 Checking It at start and finish
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow executor principal tests
# Purpose: verify rejection of principal mismatch for both start and finish
# Read-only: test runs only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway.test_start_rejects_different_executor_principal \
  tests.test_execution_gateway.TestExecutionGateway.test_finish_rejects_different_executor_principal \
  -v
