# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.2 Wrapping It in a Transaction
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB initialization and integration tests
# Changes: none (test run only; no change to production)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration -v
