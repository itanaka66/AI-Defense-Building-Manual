# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 259 — Chapter 2: Production SSH and Reading
# Run on: LXC401
# Script 2 of chapter 2 in this part

cd /usr/local/libexec && PYTHONPATH=/usr/local/libexec /usr/bin/python3 - <<'PY'
import json
from firewall_inspect_snapshot import inspect_snapshot, FirewallError

try:
    result = inspect_snapshot("8.8.8.8")
    print(json.dumps(result, sort_keys=True, indent=2))
    print("SNAPSHOT_DIAGNOSTIC_PASS")
except FirewallError as exc:
    print(json.dumps({
        "diagnostic": "failed",
        "error": str(exc),
        "mutated": False
    }, sort_keys=True))
    raise SystemExit(2)
PY
