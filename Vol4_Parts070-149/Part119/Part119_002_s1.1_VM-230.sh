# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the new API token CLI tests
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens_cli -v
