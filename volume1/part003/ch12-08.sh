# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.4 Reconciling Counts with the Wazuh Side
# Run on: security-core VM 220 (root)
# Script 8 of chapter 12 in this part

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
