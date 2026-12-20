# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 2: Anomalies in the Response and Token Loading
# Section: 2.2 The Token File's Encoding
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: re-run the existing Wazuh relay conversion tests
# Changes: none (except cache generation by running tests)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_wazuh_relay -v'
