# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 3: All Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: regression check of the whole shadow test suite
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
