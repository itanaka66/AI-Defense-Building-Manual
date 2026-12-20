# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 2: Reconciling Wazuh and the DB Event by Event
# Section: 2.4 Fixing the Range to Reconcile
# Run on: security-core VM 220 (root)
# Script 6 of chapter 2 in this part

python3 - <<'PY'
import json

path = "/var/ossec/logs/alerts/alerts.json"
start_offset = 2178712

timestamps = []
event_ids = []

with open(path, "rb") as f:
    f.seek(start_offset)

    for line in f:
        try:
            alert = json.loads(line)
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue

        ts = alert.get("timestamp")
        event_id = alert.get("id")

        if isinstance(ts, str):
            timestamps.append(ts)
        if isinstance(event_id, str):
            event_ids.append(event_id)

print("scope_count:", len(event_ids))
print("earliest_timestamp:", min(timestamps) if timestamps else None)
print("latest_timestamp:", max(timestamps) if timestamps else None)
print("first_event_id:", event_ids[0] if event_ids else None)
print("last_event_id:", event_ids[-1] if event_ids else None)
PY
