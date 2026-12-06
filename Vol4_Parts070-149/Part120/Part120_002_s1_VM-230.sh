# Run on: ai-defense-manager VM
# Run as: root
# Purpose: old API compatibility tests for verify_token
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens.TestApiTokens.test_verify_token_preserves_legacy_contract_and_last_used -v
