# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the execution migration tests alone
# Changes: none (in-memory test DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionStateMigration -v
