qm guest exec 220 -- bash -c '
python3 -c "
import json
from pathlib import Path

p = Path(\"/var/ossec/logs/alerts/alerts.json\")
if not p.exists():
    raise SystemExit(\"FAIL: alerts.json not found\")

count = 0
with p.open() as f:
    for line in f:
        try:
            e = json.loads(line)
        except Exception:
            continue

        rule = e.get(\"rule\", {})
        data = e.get(\"data\", {})

        if rule.get(\"id\") in (\"100101\", \"100106\") and data.get(\"event\") == \"POSTGRESQL_AUTH_FAILURE\":
            print(json.dumps({
                \"timestamp\": e.get(\"timestamp\"),
                \"rule_id\": rule.get(\"id\"),
                \"level\": rule.get(\"level\"),
                \"srcip\": data.get(\"srcip\"),
                \"agent\": e.get(\"agent\", {}).get(\"name\")
            }, ensure_ascii=False))
            count += 1

print(\"MATCH_COUNT:\", count)
"
'
