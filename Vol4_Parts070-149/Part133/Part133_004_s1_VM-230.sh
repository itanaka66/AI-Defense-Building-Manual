# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression check of the execution gateway and DB initialization tests
# Changes: none (only a temporary test DB created)

cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_gateway
