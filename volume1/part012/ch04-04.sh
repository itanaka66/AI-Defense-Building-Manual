# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 4: The Analysis API
# Section: 4.1 Creating the API
# Run on: VM 230 ai-defense-manager (root)
# Script 4 of chapter 4 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B -c 'import ast; p="/opt/ai-defense-manager/app/api/analysis.py"; ast.parse(open(p, encoding="utf-8").read()); print("API_SYNTAX_OK")'
