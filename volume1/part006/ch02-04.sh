# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 2: Reconciling Wazuh and the DB Event by Event
# Section: 2.3 Checking That the Latest Alerts Are Ingested
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import json
from collections import deque

path = "/var/ossec/logs/alerts/alerts.json"
last = deque(maxlen=5)

with open(path, "rb") as f:
    for line in f:
        try:
            obj = json.loads(line)
            last.append({
                "id": obj.get("id"),
                "timestamp": obj.get("timestamp"),
                "rule_id": obj.get("rule", {}).get("id"),
                "rule_level": obj.get("rule", {}).get("level"),
                "agent_id": obj.get("agent", {}).get("id"),
            })
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue

print("=== LAST 5 ALERT METADATA ===")
for item in last:
    print(json.dumps(item, ensure_ascii=False))
PY

echo
echo "=== COLLECTOR LOG SINCE SUCCESSFUL START ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 15:31:53 UTC" \
  --no-pager \
  | tail -n 40
