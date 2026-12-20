# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.11 Correlation Test over the Actual Forwarding Path
# Run on: the Proxmox host (root@pve)
# Script 15 of chapter 6 in this part

qm guest exec 220 -- bash -c '
python3 - <<'"'"'PY'"'"'
import json
from collections import deque
from pathlib import Path

path = Path("/var/ossec/logs/alerts/alerts.json")
matches = deque(maxlen=20)

with path.open(encoding="utf-8") as f:
    for line in f:
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue

        agent = event.get("agent", {})
        rule = event.get("rule", {})

        if agent.get("id") == "004" and rule.get("id") in ("100101", "100106"):
            matches.append({
                "timestamp": event.get("timestamp"),
                "agent": agent.get("name"),
                "rule_id": rule.get("id"),
                "level": rule.get("level"),
                "description": rule.get("description")
            })

print("===== POSTGRESQL AUTHENTICATION ALERTS =====")
for item in matches:
    print(json.dumps(item, ensure_ascii=False))

print("===== CORRELATION RESULT =====")
if any(item["rule_id"] == "100106" for item in matches):
    print("SUCCESS: Rule 100106 detected")
else:
    print("NOT YET DETECTED: Rule 100106 not found")
PY
'
