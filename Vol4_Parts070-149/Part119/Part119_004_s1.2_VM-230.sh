# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of all API token tests
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens \
  tests.test_api_auth \
  tests.test_api_tokens_cli -v
