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
