# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 4: The Analysis API
# Section: 4.3 Restarting Uvicorn
# Run on: VM 230 ai-defense-manager (root)
# Script 14 of chapter 4 in this part

curl -sS --max-time 5 http://127.0.0.1:8000/openapi.json | python3 -c 'import json,sys; d=json.load(sys.stdin); print(json.dumps(d["paths"],ensure_ascii=False,indent=2))'
