# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 3: Adding Tests
# Section: 3.1 Migrating While Keeping Verification Records
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: get the traceback of the integration test failure
# Changes: none (uses only a temporary DB)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest -v tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration.test_database_initialization_migrates_execution_records_with_verification_history'
