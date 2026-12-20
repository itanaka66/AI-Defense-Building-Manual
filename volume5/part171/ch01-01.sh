# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 1: The Test-Only Virtual Environment
# Section: 1.1 Creating It
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m venv .test-venv && ./.test-venv/bin/python -m pip install -r requirements.lock pytest==9.2.0
