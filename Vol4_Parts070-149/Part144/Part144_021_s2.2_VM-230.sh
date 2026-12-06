# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Wazuh API test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_wazuh_api_edges.py /opt/ai-defense-manager/tests/test_wazuh_api_edges.py.pre-principal
