# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 3: Adding Tests
# Section: 3.2 Foreign Keys Return Even on Failure
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the whole shadow test suite
# Changes: none (uses only a temporary DB and test data)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
