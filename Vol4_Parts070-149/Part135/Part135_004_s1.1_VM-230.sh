# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: check the DB failure 503 test alone
# Changes: none (uses a temporary test DB)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_api.TestExecutionAPI.test_claim_returns_503_when_database_is_unavailable -v'
