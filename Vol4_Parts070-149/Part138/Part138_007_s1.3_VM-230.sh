# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-check the SQL strings in the API token issue and revoke tests
# Changes: none (read-only)

sed -n '76,100p' /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py
sed -n '340,365p' /var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py
