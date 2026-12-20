# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.2 Saving the Originals and Replacing
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Wazuh API test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_wazuh_api_edges.py /opt/ai-defense-manager/tests/test_wazuh_api_edges.py.pre-principal
