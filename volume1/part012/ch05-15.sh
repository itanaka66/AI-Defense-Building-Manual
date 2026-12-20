# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.4 What Can Be Read Through the Wazuh API
# Run on: security-core VM 220 (root)
# Script 15 of chapter 5 in this part

curl -k -sS --max-time 10 https://127.0.0.1:55000/openapi.json | python3 -c 'import json,sys; d=json.load(sys.stdin); [(print(p+"  ["+",".join(sorted(v.keys()))+"]")) for p,v in sorted(d.get("paths",{}).items()) if any(k in p.lower() for k in ("alert","agent","security","manager","cluster","rule"))]'
