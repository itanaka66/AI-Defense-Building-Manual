# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.4 Reconciling Counts with the Wazuh Side
# Run on: security-core VM 220 (root)
# Script 9 of chapter 12 in this part

python3 - <<'PY'
import json
from collections import defaultdict

path = "/var/ossec/logs/alerts/alerts.json"
start = "2026-11-18T11:00:48"

stats = defaultdict(lambda: {
    "total": 0,
    "srcip": 0,
    "srcport": 0,
    "first": None,
    "latest": None
})

with open(path, encoding="utf-8") as f:
    for line in f:
        try:
            a = json.loads(line)
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue

        ts = a.get("timestamp", "")
        if ts < start:
            continue

        agent = a.get("agent", {})
        name = agent.get("name", "unknown") if isinstance(agent, dict) else "unknown"
        data = a.get("data", {})
        if not isinstance(data, dict):
            data = {}

        s = stats[name]
        s["total"] += 1

        if data.get("srcip") not in (None, ""):
            s["srcip"] += 1
        if data.get("srcport") not in (None, ""):
            s["srcport"] += 1

        if s["first"] is None or ts < s["first"]:
            s["first"] = ts
        if s["latest"] is None or ts > s["latest"]:
            s["latest"] = ts

print("Collector start:", start)
print("Agent | Alerts | srcip | srcport | First | Latest")
for name, s in sorted(stats.items()):
    print(
        f"{name} | {s['total']} | {s['srcip']} | "
        f"{s['srcport']} | {s['first']} | {s['latest']}"
    )
PY
