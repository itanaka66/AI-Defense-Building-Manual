# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.4 Action Candidates (action.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 19 of chapter 6 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c "from pathlib import Path; p=Path('/opt/ai-defense-manager/app/schemas/action.py'); compile(p.read_text(), str(p), 'exec'); print('ACTION_SYNTAX_OK')"
