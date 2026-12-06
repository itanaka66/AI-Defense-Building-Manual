# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the shadow authentication tests
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_auth -q'
