# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.10 End-to-End Forwarding Test
# Run on: the Proxmox host (root@pve)
# Script 11 of chapter 5 in this part

qm guest exec 220 -- bash -c '
python3 - <<'"'"'PY'"'"'
import json
from pathlib import Path

path = Path("/var/ossec/logs/alerts/alerts.json")

if not path.exists():
    raise SystemExit("FAIL: alerts.json not found")

matches = []

with path.open() as f:
    for line in f:
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            continue

        rule = obj.get("rule", {})
        agent = obj.get("agent", {})

        if (
            str(rule.get("id")) == "100104"
            and str(agent.get("id")) == "004"
            and "POSTGRESQL_WARNING" in obj.get("full_log", "")
        ):
            matches.append(obj)

if matches:
    print("PASS: PostgreSQL test alert received")
    for obj in matches[-3:]:
        print(json.dumps({
            "timestamp": obj.get("timestamp"),
            "agent": obj.get("agent", {}).get("name"),
            "agent_id": obj.get("agent", {}).get("id"),
            "rule_id": obj.get("rule", {}).get("id"),
            "level": obj.get("rule", {}).get("level"),
            "description": obj.get("rule", {}).get("description")
        }, ensure_ascii=False, indent=2))
else:
    print("NOT FOUND: alert has not appeared yet")
PY
'
