# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 3: File Saving in the CLI
# Section: 3.4 Path Specification
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check with all shadow tests
# Changes: none (temporary test DB and mocks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
