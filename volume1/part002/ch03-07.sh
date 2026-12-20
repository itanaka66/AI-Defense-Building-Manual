# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.8 Changing the Output Format to JSON
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 3 in this part

pct exec 109 -- bash -c '
systemctl stop postgresql-wazuh-filter.service

python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/usr/local/sbin/postgresql-wazuh-filter.py")
s = p.read_text()

s = s.replace("import os\nimport re\nimport time", "import json\nimport os\nimport re\nimport time")

s = s.replace(
    "return f\"{timestamp} {event}\\n\"",
    "return json.dumps({\"timestamp\": timestamp, \"event\": event}, ensure_ascii=True) + \"\\n\""
)

p.write_text(s)
PY

python3 -m py_compile /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== JSON OUTPUT TEST ====="
python3 - <<'"'"'PY'"'"'
import importlib.util
import json

path = "/usr/local/sbin/postgresql-wazuh-filter.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

sample = "2026-11-18 15:10:00 JST [1234] app@db FATAL: password authentication failed for user SECRET_USER"
result = module.classify(sample)
obj = json.loads(result)

assert obj["event"] == "POSTGRESQL_AUTH_FAILURE"
assert "SECRET_USER" not in result
assert "password authentication failed" not in result

print(json.dumps(obj, ensure_ascii=False))
print("PASS: valid JSON; sensitive message excluded")
PY
'
