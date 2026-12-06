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
