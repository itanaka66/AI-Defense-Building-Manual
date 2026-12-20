# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 1: Creating the AI Analysis Service
# Section: 1.2 ai_analysis.py (First Version)
# Run on: VM 230 ai-defense-manager (root)
# Script 6 of chapter 1 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c "from pathlib import Path; p=Path('/opt/ai-defense-manager/app/services/ai_analysis.py'); compile(p.read_text(), str(p), 'exec'); print('AI_ANALYSIS_SYNTAX_OK')"
