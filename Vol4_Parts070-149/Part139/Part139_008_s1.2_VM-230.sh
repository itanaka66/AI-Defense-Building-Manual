# Run on: ai-defense-manager VM
# Run as: root
# Purpose: dependency history initialization and API integration tests
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_history tests.test_dependency_history_api -q'
