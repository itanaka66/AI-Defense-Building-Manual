# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 1: Tests for the Worker and the CLI
# Section: 1.2 The CLI's Exit Codes
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check with all shadow tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -v
