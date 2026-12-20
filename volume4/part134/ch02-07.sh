# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 2: Fixing the Initialization
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression tests of DB initialization and the execution gateway
# Changes: none (runs only shadow tests)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_gateway'
