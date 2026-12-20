# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 1: Cancellation
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow cancellation principal tests
# Purpose: verify rejection and unchanged state on principal mismatch
# Read-only: test runs only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionCancellation.test_cancel_request_rejects_different_executor_principal \
  tests.test_execution_gateway.TestExecutionCancellation.test_cancel_confirmation_rejects_different_executor_principal \
  -v
