# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 1: The Test-Only Virtual Environment
# Section: 1.2 The Signing Library
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./.test-venv/bin/python -m compileall -q app tests && ./.test-venv/bin/python -m pytest -q
