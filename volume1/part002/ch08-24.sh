# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 24 of chapter 8 in this part

pct exec 109 -- python3 - <<'PY'
import importlib.util
import json

path = "/tmp/postgresql-wazuh-filter-integrated.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

def check(condition, message):
    if not condition:
        raise AssertionError("FAIL: " + message)
    print("PASS:", message)

def received(pid, host, now):
    return mod.classify(
        f"2026-11-18 07:14:03 UTC [{pid}] "
        f"[unknown]@[unknown] LOG: connection received: host={host} port=54321",
        now=now
    )

def auth_failure(pid, now):
    result = mod.classify(
        f"2026-11-18 07:14:04 UTC [{pid}] FATAL: "
        "password authentication failed for user test",
        now=now
    )
    return json.loads(result)

# PID reuse
mod.connections.clear()
received(30001, "192.0.2.10", 100)
received(30001, "192.0.2.20", 101)
event = auth_failure(30001, 102)
check(event.get("srcip") == "192.0.2.20", "PID reuse uses latest IP")

# TTL expiration
mod.connections.clear()
received(30002, "192.0.2.30", 100)
event = auth_failure(30002, 401)
check("srcip" not in event, "Expired IP is not attached")

# Invalid host
mod.connections.clear()
received(30003, "not-an-ip", 100)
check("30003" not in mod.connections, "Invalid IP is rejected")

# Maximum connection count
mod.connections.clear()
for i in range(mod.MAX_CONNECTIONS):
    mod.connections[str(i)] = ("192.0.2.1", 100)

received(40000, "192.0.2.40", 101)
check(len(mod.connections) == mod.MAX_CONNECTIONS, "Connection map stays within limit")
check("40000" in mod.connections, "Newest connection is retained")

print("ALL EDGE TESTS PASSED")
PY
