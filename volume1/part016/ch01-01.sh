# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 1: Checking the Current Application
# Section: 1.1 File Layout
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 1 in this part

find /opt/ai-defense-manager -maxdepth 3 -type f ! -path '*/venv/*' ! -path '*/__pycache__/*' ! -name '*.pyc' -printf '%P\n' | sort | head -n 100
