# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.2 Making the Rejection Message Match the Limit
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the shadow change difference and Python syntax
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/app/main.py.pre-dynamic-body-limit-message /var/tmp/ai-defense-manager-shadow/app/main.py
/opt/ai-defense-manager/venv/bin/python -c 'import ast; from pathlib import Path; ast.parse(Path("/var/tmp/ai-defense-manager-shadow/app/main.py").read_text()); print("Python syntax OK")'
