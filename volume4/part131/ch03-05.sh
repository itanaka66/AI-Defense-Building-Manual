# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 3: Tests for the Relay Communication
# Section: 3.2 Tests for the Wazuh API
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression check with unit tests of the whole shadow
# Changes: none (except cache generation by running tests)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
