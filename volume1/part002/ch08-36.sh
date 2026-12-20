# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.10 Final Check of Source-IP Correlation
# Run on: the Proxmox host (root@pve)
# Script 36 of chapter 8 in this part

qm guest exec 220 -- bash -c '
python3 - <<'"'"'PY'"'"'
import json
from pathlib import Path

path = Path("/var/ossec/logs/alerts/alerts.json")
matches = []

with path.open() as f:
    for line in f:
        try:
            e = json.loads(line)
        except json.JSONDecodeError:
            continue

        rule = e.get("rule", {})
        data = e.get("data", {})

        if rule.get("id") == "100106" and data.get("event") == "POSTGRESQL_AUTH_FAILURE":
            matches.append({
                "timestamp": e.get("timestamp"),
                "rule_id": rule.get("id"),
                "level": rule.get("level"),
                "srcip": data.get("srcip"),
                "agent": e.get("agent", {}).get("name"),
                "description": rule.get("description")
            })

print("===== LATEST CORRELATION ALERTS =====")
for item in matches[-5:]:
    print(json.dumps(item, ensure_ascii=False))

print("TOTAL_CORRELATION_ALERTS:", len(matches))
PY
'
