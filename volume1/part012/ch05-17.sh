# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.4 What Can Be Read Through the Wazuh API
# Run on: security-core VM 220 (root)
# Script 17 of chapter 5 in this part

curl -k -sS --max-time 10 https://127.0.0.1:55000/openapi.json | python3 -c 'import json,sys; d=json.load(sys.stdin); p=d.get("paths",{}).get("/events",{}); print(json.dumps(p.get("post",{}),ensure_ascii=False,indent=2))'
