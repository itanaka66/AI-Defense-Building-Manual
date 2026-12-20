# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.8 Testing IPv4, IPv6 and Leak Prevention
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 7 in this part

pct exec 109 -- bash -c '
set -e

python3 - <<'"'"'PY'"'"'
import importlib.util
import json

path = "/tmp/postgresql-wazuh-filter-ip.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

def check(condition, message):
    if not condition:
        raise SystemExit("FAIL: " + message)
    print("PASS:", message)

# IPv4
m.connections.clear()
m.classify(
    "2026-11-18 15:40:00 JST [12345] postgres@postgres LOG: connection received: host=192.0.2.10 port=54321",
    now=100
)
result = m.classify(
    "2026-11-18 15:40:01 JST [12345] attacker@postgres FATAL: password authentication failed for user SECRET_USER",
    now=101
)
obj = json.loads(result)
check(obj.get("source_ip") == "192.0.2.10", "IPv4 PID correlation")
check(set(obj) == {"timestamp", "event", "source_ip"}, "Only approved JSON fields emitted")
check("SECRET_USER" not in result and "password authentication failed" not in result, "No username or raw authentication message")
check("54321" not in result and "12345" not in result, "No port or PID emitted")
check("12345" not in m.connections, "PID mapping cleared after authentication failure")

# IPv6
m.connections.clear()
m.classify(
    "2026-11-18 15:41:00 JST [23456] postgres@postgres LOG: connection received: host=2001:0db8:0000:0000:0000:0000:0000:0001 port=54322",
    now=200
)
result6 = m.classify(
    "2026-11-18 15:41:01 JST [23456] attacker@postgres FATAL: password authentication failed for user SECRET_USER",
    now=201
)
obj6 = json.loads(result6)
check(obj6.get("source_ip") == "2001:db8::1", "IPv6 extraction and canonicalization")

# Expired mapping
m.connections.clear()
m.classify(
    "2026-11-18 15:42:00 JST [34567] postgres@postgres LOG: connection received: host=198.51.100.20 port=54323",
    now=10
)
expired = m.classify(
    "2026-11-18 15:47:01 JST [34567] attacker@postgres FATAL: password authentication failed for user SECRET_USER",
    now=311
)
check("source_ip" not in json.loads(expired), "Expired PID mapping rejected")

# Hostname is not accepted as an IP
m.connections.clear()
m.classify(
    "2026-11-18 15:48:00 JST [45678] postgres@postgres LOG: connection received: host=attacker.example port=54324",
    now=400
)
invalid = m.classify(
    "2026-11-18 15:48:01 JST [45678] attacker@postgres FATAL: password authentication failed for user SECRET_USER",
    now=401
)
check("source_ip" not in json.loads(invalid), "Non-IP hostname rejected")

print("ALL FILTER TESTS PASSED")
PY
'
