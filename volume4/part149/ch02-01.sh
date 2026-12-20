# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 2: Wazuh Integration and Dependency Monitoring
# Section: 2.1 Wazuh Relay Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: verify Wazuh relay communication and the API boundary
# Changes: none (test runs only)
cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q tests/test_wazuh_relay.py tests/test_wazuh_api_edges.py
