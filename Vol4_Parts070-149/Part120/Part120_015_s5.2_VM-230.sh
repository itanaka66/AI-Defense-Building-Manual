# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: verify the analysis ID, Wazuh ID and API authentication tests together
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_analysis_identity_api \
  tests.test_wazuh_analysis_identity_api \
  tests.test_api_auth \
  -v
