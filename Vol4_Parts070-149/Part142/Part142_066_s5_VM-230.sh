# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production test file
# Changes: creates a new backup file. The original is not changed

cp -a /opt/ai-defense-manager/tests/test_execution_gateway.py /opt/ai-defense-manager/tests/test_execution_gateway.py.pre-principal
