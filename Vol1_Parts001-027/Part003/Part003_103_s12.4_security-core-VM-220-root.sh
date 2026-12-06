python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"
counts = Counter()
total = 0

with open(path, encoding="utf-8") as f:
    for line in f:
        try:
            alert = json.loads(line)
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue

        total += 1
        data = alert.get("data")
        if not isinstance(data, dict):
            counts["no_data_object"] += 1
            continue

        for key in ("srcip", "srcport", "dstip", "dstport"):
            if data.get(key) not in (None, ""):
                counts[f"has_{key}"] += 1

        if not any(data.get(k) not in (None, "") for k in
                   ("srcip", "srcport", "dstip", "dstport")):
            counts["no_network_fields"] += 1

print("Total alerts:", total)
for key, value in sorted(counts.items()):
    print(f"{key}: {value}")
PY
