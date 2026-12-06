# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: run the 6 dedicated RequestBodyLimitMiddleware tests
# Changes: none (PYTHONDONTWRITEBYTECODE=1 suppresses cache generation)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_request_body_limit -v'
