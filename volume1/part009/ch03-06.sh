# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 3: Recovery Plan and Preparation
# Section: 3.5 Validating the 19th (No Writes to the DB)
# Run on: security-core VM 220 (root)
# Script 6 of chapter 3 in this part

runuser -u wazuh-collector -- python3 - <<'PY'
import gzip
import json
import sys

sys.path.insert(0, "/usr/local/lib/wazuh-collector")
import collector

path = "/var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz"

total = 0
json_errors = 0
extract_errors = 0
missing_event_id = 0
missing_timestamp = 0
valid_events = 0

with gzip.open(path, "rt", encoding="utf-8") as f:
    for line in f:
        total += 1
        try:
            raw = json.loads(line)
        except (json.JSONDecodeError, UnicodeDecodeError):
            json_errors += 1
            continue

        try:
            event = collector.extract_event(raw)
        except Exception:
            extract_errors += 1
            continue

        if not event:
            extract_errors += 1
            continue

        if not event.get("event_id"):
            missing_event_id += 1
        if not event.get("event_timestamp"):
            missing_timestamp += 1

        if event.get("event_id") and event.get("event_timestamp"):
            valid_events += 1

print(f"total_lines={total}")
print(f"json_errors={json_errors}")
print(f"extract_errors={extract_errors}")
print(f"missing_event_id={missing_event_id}")
print(f"missing_timestamp={missing_timestamp}")
print(f"valid_events={valid_events}")
print("archive_validation=" +
      ("OK" if total == 9039 and json_errors == 0
       and extract_errors == 0 and missing_event_id == 0
       and missing_timestamp == 0 and valid_events == total
       else "FAILED"))
PY
