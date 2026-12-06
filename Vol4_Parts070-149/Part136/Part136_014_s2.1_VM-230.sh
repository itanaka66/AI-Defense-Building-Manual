# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: run all execution gateway tests
# Changes: none (temporary DBs created by tests are discarded at the end)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_gateway -v'
