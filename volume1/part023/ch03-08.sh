# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.4 What Are Those Three Lines?
# Run on: security-core VM 220 (root)
# Script 8 of chapter 3 in this part

python3 - <<'PY'
import json
from pathlib import Path
from collections import Counter

p = Path("/var/log/wazuh-indexer/wazuh-cluster_server.json")
terms = ("ai-defense-reader", "ai_defense_alerts_read")
counts = Counter()

with p.open(errors="replace") as f:
    for line in f:
        if not any(term in line.lower() for term in terms):
            continue
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            continue

        counts[(
            obj.get("component", "<missing>"),
            obj.get("type", "<missing>"),
            obj.get("level", "<missing>")
        )] += 1

print("MATCHED_LOG_CATEGORIES:")
for (component, log_type, level), count in sorted(counts.items()):
    print({
        "component": component,
        "type": log_type,
        "level": level,
        "count": count
    })
PY
