# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.4 What Are Those Three Lines?
# Run on: security-core VM 220 (root)
# Script 6 of chapter 3 in this part

python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/log/wazuh-indexer/wazuh-cluster_server.json")
terms = ("ai-defense-reader", "ai_defense_alerts_read")

with p.open(errors="replace") as f:
    for line in f:
        if not any(term in line.lower() for term in terms):
            continue
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            continue

        print({
            "timestamp": obj.get("@timestamp") or obj.get("timestamp"),
            "level": obj.get("log.level") or obj.get("level"),
            "logger": obj.get("log.logger") or obj.get("logger"),
            "event_dataset": obj.get("event.dataset"),
        })
PY
