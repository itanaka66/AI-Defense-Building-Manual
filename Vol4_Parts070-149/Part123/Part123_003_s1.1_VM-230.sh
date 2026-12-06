# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of existing tests after fixing claim_execution
# Changes: none (shadow test run only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway -v
