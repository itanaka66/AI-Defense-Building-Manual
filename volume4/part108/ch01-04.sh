# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 1: Recovery
# Section: 1.3 Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow TestExecutionRecoveryResolution
# Purpose: run normal and rejection tests of recovery processing
# Read-only: test runs only. The DB is in-memory

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionRecoveryResolution -v
