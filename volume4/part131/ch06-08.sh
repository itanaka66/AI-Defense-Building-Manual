# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.2 Tests for the HTTPS Check in the Settings
# Run on: VM 230
# Script 8 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: run the 2 HTTPS settings tests with bytecode generation disabled
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_config -v'
