# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.2 Tests for the HTTPS Check in the Settings
# Run on: VM 230
# Script 9 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: regression check of the whole shadow including the new settings tests
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
