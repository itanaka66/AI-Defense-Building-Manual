# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 3: Improving the AI Analysis Service
# Section: 3.3 ai_analysis.py (Improved Version)
# Run on: VM 230 ai-defense-manager (root)
# Script 7 of chapter 3 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c 'import ast; p="/opt/ai-defense-manager/app/services/ai_analysis.py"; ast.parse(open(p, encoding="utf-8").read()); print("SYNTAX_OK")'
