# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.3 Running the Whole Production Test Suite
# Run on: VM 230
# Script 10 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the Python syntax of the fixed production file
# Changes: syntax check only (pycache may be generated)
 /opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/analysis_history.py
