python3 - <<'PY'
import json

path = "/var/ossec/logs/alerts/alerts.json"
count = 0
invalid = 0

with open(path, "rb") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            json.loads(line)
            count += 1
        except (json.JSONDecodeError, UnicodeDecodeError):
            invalid += 1

print("valid_json_records:", count)
print("invalid_records:", invalid)
PY
