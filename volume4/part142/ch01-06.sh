# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check collecting and importing the production tests
# Changes: none (test bodies are not run)

cd /opt/ai-defense-manager && ./venv/bin/python -m pytest --collect-only -q tests
