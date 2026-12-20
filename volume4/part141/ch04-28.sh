# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.5 Loading the App to Check
# Run on: VM 230
# Script 28 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: Python syntax check of the whole production app
# Changes: none (only cache generation by py_compile)

cd /opt/ai-defense-manager && ./venv/bin/python -m compileall -q app
