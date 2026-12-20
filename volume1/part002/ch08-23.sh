# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 23 of chapter 8 in this part

pct exec 109 -- python3 - <<'PY'
import importlib.util
import json

path = "/tmp/postgresql-wazuh-filter-integrated.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

def check(condition, message):
    if not condition:
        raise AssertionError(message)
    print("PASS:", message)

# IPv4
mod.connections.clear()
mod.classify(
    "2026-11-18 07:14:03.621 UTC [15614] [unknown]@[unknown] "
    "LOG:  connection received: host=192.168.0.211 port=54188",
    now=100
)
result = mod.classify(
    "2026-11-18 07:14:04.000 UTC [15614] FATAL: "
    "password authentication failed for user \"secret_user\" "
    "STATEMENT: SELECT 'secret_password';",
    now=101
)
event = json.loads(result)
check(event.get("srcip") == "192.168.0.211", "IPv4 PID correlation")
check(set(event) == {"timestamp", "event", "srcip"}, "No SQL or credentials in output")
check("secret" not in result, "Sensitive text excluded")

# IPv6
mod.connections.clear()
mod.classify(
    "2026-11-18 07:15:00 UTC [20001] [unknown]@[unknown] "
    "LOG:  connection received: host=2001:db8::10 port=54321",
    now=200
)
result = mod.classify(
    "2026-11-18 07:15:01 UTC [20001] FATAL: "
    "password authentication failed for user \"test\"",
    now=201
)
check(json.loads(result).get("srcip") == "2001:db8::10", "IPv6 PID correlation")

# Local connection
mod.connections.clear()
mod.classify(
    "2026-11-18 07:16:00 UTC [20002] [unknown]@[unknown] "
    "LOG:  connection received: host=[local]",
    now=300
)
check("20002" not in mod.connections, "Local socket is not treated as an IP")

# Missing IP
result = mod.classify(
    "2026-11-18 07:16:01 UTC [20002] FATAL: "
    "password authentication failed for user \"test\"",
    now=301
)
check("srcip" not in json.loads(result), "Missing IP does not create a false source")

# Normal warning
result = mod.classify(
    "2026-11-18 07:17:00 UTC [20003] postgres@postgres WARNING: "
    "synthetic warning with private details",
    now=400
)
event = json.loads(result)
check(event["event"] == "POSTGRESQL_WARNING", "WARNING event preserved")
check(set(event) == {"timestamp", "event"}, "WARNING details are sanitized")

print("ALL TESTS PASSED")
PY
