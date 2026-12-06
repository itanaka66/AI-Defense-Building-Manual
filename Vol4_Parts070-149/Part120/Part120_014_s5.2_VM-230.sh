# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: verify that the Wazuh analysis API rejects an unassigned principal
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_wazuh_analysis_identity_api.TestWazuhAnalysisIdentityApi.test_wazuh_analyze_rejects_unassigned_principal \
  -v
