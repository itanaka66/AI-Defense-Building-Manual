python3 - <<'PY'
import json
import re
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

        if obj.get("level") != "ERROR":
            continue

        message = obj.get("message", "")
        match = re.search(
            r'([A-Za-z_$][A-Za-z0-9_.$]*(?:Exception|Error))',
            message
        )

        print({
            "timestamp": obj.get("timestamp"),
            "component": obj.get("component"),
            "exception_class": match.group(1) if match else "not_identified"
        })
PY
