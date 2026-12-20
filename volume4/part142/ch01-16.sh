# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 16 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check collecting and importing the production tests
# Changes: none

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest --collect-only -q tests
