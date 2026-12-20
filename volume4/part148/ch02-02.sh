# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 2: Fixing and Confirming in the Shadow
# Section: 2.1 Adding Language Rules to the Prompt
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: syntax check of the shadow AI analysis service
# Changes: syntax check only
/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/services/ai_analysis.py
