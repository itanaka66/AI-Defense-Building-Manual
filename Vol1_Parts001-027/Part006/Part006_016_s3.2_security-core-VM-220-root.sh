python3 - <<'PY'
import json
import hashlib

path = "/var/ossec/logs/alerts/alerts.json"
start_offset = 2178712

start = "2026-11-18T15:15:10.963+0000"
end   = "2026-11-18T20:31:14.188+0000"

ids = []

with open(path, "rb") as f:
    f.seek(start_offset)

    for line in f:
        try:
            alert = json.loads(line)
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue

        ts = alert.get("timestamp")
        event_id = alert.get("id")

        if (
            isinstance(ts, str)
            and start <= ts <= end
            and isinstance(event_id, str)
            and event_id
        ):
            ids.append(event_id)

payload = "\n".join(sorted(ids)).encode("utf-8")

print("source_count:", len(ids))
print("source_unique_ids:", len(set(ids)))
print("source_sha256:", hashlib.sha256(payload).hexdigest())
PY
