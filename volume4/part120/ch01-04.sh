# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 1: Compatibility of verify_token()
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of the whole shadow including the added tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
