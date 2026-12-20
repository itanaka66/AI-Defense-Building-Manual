# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 3: Tests for the Relay Communication
# Section: 3.1 Creating the Tests
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: combined check of the 17 Wazuh relay tests
# Changes: none (except cache generation by running tests)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_wazuh_relay tests.test_wazuh_relay_http -v'
