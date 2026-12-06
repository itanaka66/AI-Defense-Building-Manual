# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the SQLite connection close tests alone
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens.TestApiTokens.test_connection_closes_on_success_and_exception -v
