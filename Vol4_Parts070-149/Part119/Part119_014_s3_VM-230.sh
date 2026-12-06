# Run on: ai-defense-manager VM
# Run as: root
# Purpose: integrated regression tests of API authentication, the token service and CLI
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth \
  tests.test_api_tokens \
  tests.test_api_tokens_cli -v
