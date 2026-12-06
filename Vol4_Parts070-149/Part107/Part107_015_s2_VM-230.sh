# Run on: ai-defense-manager VM
# Run as: root
# Target: all of shadow tests.test_execution_gateway
# Purpose: regression check after adding the principal rejection tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v
