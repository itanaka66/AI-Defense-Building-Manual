# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 110 — Chapter 3: Token Management Tests
# Section: 3.4 Expiry and last_used_at
# Run on: VM 230
# Script 9 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of the whole shadow test suite
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
