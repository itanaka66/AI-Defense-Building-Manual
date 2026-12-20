# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 15 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: install pytest into the test-only venv
# Changes: /var/tmp/aidm-test-venv only

/var/tmp/aidm-test-venv/bin/python -m pip install pytest
