# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 13 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a test-only Python environment
# Changes: creates only /var/tmp/aidm-test-venv

python3 -m venv /var/tmp/aidm-test-venv
