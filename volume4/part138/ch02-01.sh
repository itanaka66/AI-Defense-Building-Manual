# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 2: Authentication and Unfinished Parts
# Section: 2.1 The Two Authentication Paths
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm all test results for the current shadow implementation
# Changes: none (test runs only)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -p "test_*.py"'
