# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: run the API token service tests including the audit principal checks
# Changes: none (test runs only)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens -v'
