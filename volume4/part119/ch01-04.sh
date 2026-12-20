# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 1: Tests for the Token CLI
# Section: 1.2 Fixing the List Display Bug
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression tests of the whole shadow project
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
