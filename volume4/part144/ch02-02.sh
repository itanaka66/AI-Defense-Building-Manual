# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.1 Differences from the Shadow Versions
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the shadow-version Analysis and Wazuh tests against the production code
# Changes: none (uses only a temporary test DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages:/var/tmp/ai-defense-manager-shadow /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short --maxfail=5 /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py
