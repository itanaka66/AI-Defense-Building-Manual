# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 1: Token CLI Audit and the Shadow DB
# Section: 1.3 Confirming the Policy with the Token Tests
# Run on: VM 230
# Script 8 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression check of the whole shadow test suite
# Changes: none (test runs only)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
