sudo -u postgres psql -X -qAt -d security_workbench -c "
SELECT event_id
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 15:15:10.963+00'
  AND event_timestamp <= TIMESTAMPTZ '2026-11-18 20:31:14.188+00'
ORDER BY event_id;
" | python3 -c '
import sys, hashlib
ids = sys.stdin.read().splitlines()
payload = "\n".join(ids).encode("utf-8")
print("db_count:", len(ids))
print("db_unique_ids:", len(set(ids)))
print("db_sha256:", hashlib.sha256(payload).hexdigest())
'
