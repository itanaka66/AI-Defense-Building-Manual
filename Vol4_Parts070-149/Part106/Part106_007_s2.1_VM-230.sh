# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution schema migration tests
# Purpose: regression check of the fixed migration
# Tests only: production DB, shadow live DB and production services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionStateMigration -v
