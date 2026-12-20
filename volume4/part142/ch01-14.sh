# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 14 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that the test-only venv was created
# Changes: none

ls -ld /var/tmp/aidm-test-venv /var/tmp/aidm-test-venv/bin/python
