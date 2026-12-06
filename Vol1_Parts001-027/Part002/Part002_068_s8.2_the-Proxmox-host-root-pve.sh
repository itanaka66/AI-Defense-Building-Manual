pct exec 109 -- bash -c '
python3 - <<'"'"'PY'"'"'
import importlib.util

path = "/tmp/postgresql-wazuh-filter-ip.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

samples = [
    "2026-11-18 06:07:47.992 UTC [198]  LOG: connection received: host=192.0.2.10",
    "2026-11-18 06:07:47.992 UTC [198] postgres@postgres LOG: connection authenticated",
    "2026-11-18 06:07:47.992 UTC [198]  FATAL: password authentication failed for user \"test\"",
]

for line in samples:
    match = m.PREFIX.match(line)
    if not match:
        print("FAIL:", line)
        raise SystemExit(1)

    print(
        "PASS:",
        "PID=", match.group("pid"),
        "SEVERITY=", match.group("severity")
    )

print("ALL PREFIX TESTS PASSED")
PY
'
