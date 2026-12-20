# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 133 — Chapter 2: Creating the Migration Tests
# Section: 2.1 Adding the Column While Keeping Existing Rows
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: verify the 2 added old audit_logs migration tests
# Changes: none (uses only a temporary shadow DB)

cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration.test_database_initialization_adds_audit_reason_preserving_legacy_rows tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration.test_database_initialization_with_legacy_audit_schema_is_idempotent
