# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.1 Symptoms
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 1 in this part

curl -fsS http://127.0.0.1:8000/openapi.json | python3 -c 'import json,sys; d=json.load(sys.stdin); print(json.dumps(d["components"]["schemas"]["WazuhAnalysisRequest"],ensure_ascii=False,indent=2))'
