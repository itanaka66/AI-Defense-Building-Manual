# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: run all recovery API tests
# Changes: none (uses only a temporary test DB)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_recovery_api'
