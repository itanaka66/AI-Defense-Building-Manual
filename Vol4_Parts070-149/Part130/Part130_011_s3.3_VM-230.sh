# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression tests of the API token CLI
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens_cli -v'
