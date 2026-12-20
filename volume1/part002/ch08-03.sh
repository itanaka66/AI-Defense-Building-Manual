# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.3 Testing the IP Correlation Logic
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 8 in this part

pct exec 109 -- bash -c '
python3 - <<'"'"'PY'"'"'
import importlib.util
import json
import time

path = "/tmp/postgresql-wazuh-filter-ip.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

now = time.monotonic()
m.connections.clear()

def check(name, condition):
    if not condition:
        raise SystemExit("FAIL: " + name)
    print("PASS:", name)

# IPv4: from connection received to authentication failure
m.classify(
    "2026-11-18 06:07:47.992 UTC [198]  LOG: connection received: host=192.0.2.10",
    now
)
event = m.classify(
    "2026-11-18 06:07:48.100 UTC [198]  FATAL: password authentication failed for user \"secret-user\"",
    now + 1
)
data = json.loads(event)
check("IPv4 PID correlation", data.get("srcip") == "192.0.2.10")
check("Sensitive text excluded", "secret-user" not in event and "password" not in event)
check("PID mapping cleared", "198" not in m.connections)

# IPv6
m.classify(
    "2026-11-18 06:08:00.000 UTC [199]  LOG: connection received: host=2001:db8::10",
    now + 2
)
event = m.classify(
    "2026-11-18 06:08:01.000 UTC [199]  FATAL: password authentication failed",
    now + 3
)
data = json.loads(event)
check("IPv6 PID correlation", data.get("srcip") == "2001:db8::10")

# TTL expiration
m.classify(
    "2026-11-18 06:09:00.000 UTC [200]  LOG: connection received: host=192.0.2.20",
    now + 4
)
event = m.classify(
    "2026-11-18 06:15:00.000 UTC [200]  FATAL: password authentication failed",
    now + 305
)
data = json.loads(event)
check("Expired IP is not attached", "srcip" not in data)

# Invalid hostname
m.classify(
    "2026-11-18 06:16:00.000 UTC [201]  LOG: connection received: host=invalid.example",
    now + 306
)
check("Invalid host rejected", "201" not in m.connections)

print("ALL IP CORRELATION TESTS PASSED")
PY
'
