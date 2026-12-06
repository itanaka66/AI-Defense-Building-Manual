# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the number of test functions in the production and shadow versions
# Changes: none

grep -c '^[[:space:]]*def test_' /opt/ai-defense-manager/tests/test_security_analysis_api.py /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py /opt/ai-defense-manager/tests/test_wazuh_api_edges.py /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py
