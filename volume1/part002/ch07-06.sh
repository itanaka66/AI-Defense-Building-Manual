# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.5 Prototyping the IP-Aware Filter
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 7 in this part

pct exec 109 -- bash -c 'cat > /tmp/postgresql-wazuh-filter-ip.py <<'"'"'PY'"'"'
#!/usr/bin/env python3

import ipaddress
import json
import re
import time

PREFIX = re.compile(
    r"^(?P<timestamp>\d{4}-\d{2}-\d{2} "
    r"\d{2}:\d{2}:\d{2}(?:\.\d+)?(?: [A-Z]{2,5})?)"
    r" \[(?P<pid>\d+)\] "
    r"(?:\S+ )?"
    r"(?P<severity>PANIC|FATAL|ERROR|WARNING|LOG):"
)

HOST = re.compile(
    r"\bhost=(?:\"([^\"]+)\"|([^\s,]+))",
    re.IGNORECASE
)

AUTH_FAILURE = re.compile(
    r"\bpassword authentication failed\b",
    re.IGNORECASE
)

EVENTS = {
    "PANIC": "POSTGRESQL_PANIC",
    "FATAL": "POSTGRESQL_FATAL",
    "ERROR": "POSTGRESQL_ERROR",
    "WARNING": "POSTGRESQL_WARNING",
}

IP_TTL = 300
MAX_CONNECTIONS = 10000

connections = {}

def extract_ip(line):
    match = HOST.search(line)
    if not match:
        return None

    value = (match.group(1) or match.group(2) or "").strip()
    value = value.strip("[]")

    if "%" in value:
        value = value.split("%", 1)[0]

    try:
        return str(ipaddress.ip_address(value))
    except ValueError:
        return None


def classify(line, now=None):
    if now is None:
        now = time.monotonic()

    match = PREFIX.match(line)
    if not match:
        return None

    timestamp = match.group("timestamp")
    pid = match.group("pid")
    severity = match.group("severity")

    # Discard stale PID/IP mappings.
    expired = [
        key for key, (_, created) in connections.items()
        if now - created > IP_TTL
    ]
    for key in expired:
        connections.pop(key, None)

    # Record the PID and source IP from the connection-received log.
    if severity == "LOG" and "connection received:" in line.lower():
        ip = extract_ip(line)

        # Do not keep an old IP when a PID is reused.
        connections.pop(pid, None)

        if ip:
            connections[pid] = (ip, now)

            while len(connections) > MAX_CONNECTIONS:
                oldest = next(iter(connections))
                connections.pop(oldest, None)

        return None

    # Discard the mapping on disconnect.
    if severity == "LOG" and "disconnection:" in line.lower():
        connections.pop(pid, None)
        return None

    if severity == "FATAL" and AUTH_FAILURE.search(line):
        event = {
            "timestamp": timestamp,
            "event": "POSTGRESQL_AUTH_FAILURE",
        }

        connection = connections.get(pid)
        if connection:
            event["source_ip"] = connection[0]

        return json.dumps(event, ensure_ascii=True) + "\n"

    if severity in EVENTS:
        event = {
            "timestamp": timestamp,
            "event": EVENTS[severity],
        }
        return json.dumps(event, ensure_ascii=True) + "\n"

    return None
PY

python3 -m py_compile /tmp/postgresql-wazuh-filter-ip.py &&
echo "Temporary filter syntax: PASS"
'
