# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 2: Integration Tests
# Section: 2.2 Fixing a Test Helper Function
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check by all shadow tests
# Changes: none (only a test-only temporary DB is used)

cd /var/tmp/ai-defense-manager-shadow || exit 1

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v
