# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.1 Symptoms
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 1 in this part

curl -fsS http://127.0.0.1:8000/openapi.json | python3 -c 'import json,sys; d=json.load(sys.stdin); p=d["paths"]["/api/v1/wazuh/analyze"]["post"]; print(json.dumps({"summary":p.get("summary"),"requestBody":p.get("requestBody"),"responses":p.get("responses")},ensure_ascii=False,indent=2))'
