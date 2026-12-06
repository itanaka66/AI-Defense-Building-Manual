# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware Wazuh API test
# Changes: test file only. The original is backed up

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py /opt/ai-defense-manager/tests/test_wazuh_api_edges.py
