# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 3: Putting It into Production
# Section: 3.2 Fixing Production
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: syntax check of the production AI analysis service
# Changes: syntax check only
/opt/ai-defense-manager/venv/bin/python -m py_compile /opt/ai-defense-manager/app/services/ai_analysis.py
