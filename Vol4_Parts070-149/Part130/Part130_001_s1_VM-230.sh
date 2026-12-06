# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: re-verify the shadow execution API authentication, principal and state transition tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_api -v
