# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the API token CLI tests together
# Changes: none

cd /var/tmp/ai-defense-manager-shadow || exit 1
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_tokens_cli tests.test_api_token_file_security -v
