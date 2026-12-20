# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 1: claim and start
# Section: 1.1 claim_execution()
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of existing tests after fixing claim_execution
# Changes: none (shadow test run only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway -v
