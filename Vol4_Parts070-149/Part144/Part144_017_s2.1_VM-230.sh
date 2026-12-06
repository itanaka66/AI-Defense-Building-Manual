# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether shadow versions of the Analysis API and Wazuh API tests exist, and their differences
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/tests/test_security_analysis_api.py /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py; diff -u /opt/ai-defense-manager/tests/test_wazuh_api_edges.py /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py
