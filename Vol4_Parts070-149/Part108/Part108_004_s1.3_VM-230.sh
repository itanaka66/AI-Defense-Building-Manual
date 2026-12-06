# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow TestExecutionRecoveryResolution
# Purpose: run normal and rejection tests of recovery processing
# Read-only: test runs only. The DB is in-memory

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionRecoveryResolution -v
