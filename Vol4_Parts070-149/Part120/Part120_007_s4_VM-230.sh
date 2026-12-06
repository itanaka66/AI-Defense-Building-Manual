# Run on: ai-defense-manager VM
# Run as: root (the tests themselves as the ai-defense user)
# Purpose: verify the API token tests as the service user
# Changes: only the shadow test DB

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_tokens tests.test_api_auth -v
