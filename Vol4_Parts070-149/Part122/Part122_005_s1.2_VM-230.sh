# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB initialization and integration tests
# Changes: none (test run only; no change to production)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration -v
