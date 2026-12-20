# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 1: The Wazuh API Tests
# Section: 1.3 Testing
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: run the shadow code and tests from the same directory
# Changes: only a temporary DB and cache created during the test run

runuser -u ai-defense -- sh -c '
cd /var/tmp/ai-defense-manager-shadow &&
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_wazuh_api_edges -v
'
