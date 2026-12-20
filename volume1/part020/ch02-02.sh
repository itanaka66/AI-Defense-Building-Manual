# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 2: Adding an Instruction About Confidence
# Section: 2.1 Fixing SYSTEM_PROMPT
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -m py_compile app/services/ai_analysis.py && echo "CONFIDENCE_PROMPT_COMPILE: OK"
