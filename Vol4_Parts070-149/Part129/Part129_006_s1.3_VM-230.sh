# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the Wazuh API edge case and principal integration tests
# Changes: only a temporary DB and cache created during the test run

runuser -u ai-defense -- sh -c '
cd /var/tmp/ai-defense-manager-shadow &&
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_wazuh_api_edges \
  tests.test_wazuh_analysis_identity_api -v
'
