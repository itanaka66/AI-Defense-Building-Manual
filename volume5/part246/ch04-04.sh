# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 4: Including It in DB Initialization
# Run on: VM 230
# Script 4 of chapter 4 in this part

cd /opt/ai-defense-manager && venv/bin/python -m unittest -v tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration.test_database_initialization_creates_execution_schema_idempotently
