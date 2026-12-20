# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.1 Differences from the Shadow Versions
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether shadow versions of the Analysis API and Wazuh API tests exist, and their differences
# Changes: none (read-only)

diff -u /opt/ai-defense-manager/tests/test_security_analysis_api.py /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py; diff -u /opt/ai-defense-manager/tests/test_wazuh_api_edges.py /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py
