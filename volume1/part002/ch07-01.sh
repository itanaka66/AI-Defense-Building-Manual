# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.1 Checking Whether Authentication-Failure Logs Contain IP Addresses
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 7 in this part

pct exec 109 -- python3 - <<'PY'
import ipaddress
import re
from collections import deque
from pathlib import Path

path = Path("/var/log/postgresql/postgresql-17-main.log")

prefix = re.compile(
    r"^(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}(?:\.\d+)?)"
    r" \[(\d+)\]"
)

auth_re = re.compile(r"password authentication failed", re.I)
received_re = re.compile(r"connection received:", re.I)
host_re = re.compile(r'\bhost[= ]+"?([^\s",]+)"?', re.I)

def extract_ips(line):
    result = []
    for candidate in re.findall(
        r'(?<![0-9A-Fa-f:.])(?:[0-9]{1,3}\.){3}[0-9]{1,3}'
        r'|(?<![0-9A-Fa-f:])[0-9A-Fa-f:]{2,}(?:%[0-9A-Za-z_.-]+)?',
        line
    ):
        try:
            ip = ipaddress.ip_address(candidate.split("%")[0])
            if str(ip) not in result:
                result.append(str(ip))
        except ValueError:
            pass
    return result

recent_connection = {}
matches = deque(maxlen=10)

with path.open(encoding="utf-8", errors="replace") as f:
    for line in f:
        m = prefix.match(line)
        if not m:
            continue

        timestamp, pid = m.groups()

        if received_re.search(line):
            ips = extract_ips(line)
            if ips:
                recent_connection[pid] = ips

        if auth_re.search(line):
            matches.append({
                "timestamp": timestamp,
                "pid": pid,
                "ip_in_auth_line": extract_ips(line),
                "ip_from_connection_received": recent_connection.get(pid, [])
            })

print("===== SANITIZED AUTHENTICATION LOG ANALYSIS =====")
print("auth_failure_count_in_file:", len(matches))
for item in matches:
    print(item)

print("===== RESULT =====")
if not matches:
    print("No matching authentication failure lines found.")
elif any(
    x["ip_in_auth_line"] or x["ip_from_connection_received"]
    for x in matches
):
    print("IP candidate found. Review PID association before implementation.")
else:
    print("No IP found in inspected authentication/connection lines.")
PY
