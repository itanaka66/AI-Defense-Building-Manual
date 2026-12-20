# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.3 Syntax and All Tests
# Run on: VM 230
# Script 13 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final regression check with all shadow tests
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -q'
