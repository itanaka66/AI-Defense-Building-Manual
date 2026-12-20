# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.1 Checking Whether Authentication-Failure Logs Contain IP Addresses
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 7 in this part

pct exec 109 -- python3 - <<'PY'
import gzip
import ipaddress
import re
from pathlib import Path

base = Path("/var/log/postgresql")
files = sorted(base.glob("postgresql-17-main.log*"))

auth_re = re.compile(r"password authentication failed", re.I)
prefix_re = re.compile(r"^(\S+)\s+\[(\d+)\]")
ip_re = re.compile(
    r'(?<![0-9A-Fa-f:.])(?:[0-9]{1,3}\.){3}[0-9]{1,3}'
    r'|(?<![0-9A-Fa-f:])[0-9A-Fa-f:]{2,}'
)

def lines(path):
    if path.suffix == ".gz":
        with gzip.open(path, "rt", encoding="utf-8", errors="replace") as f:
            yield from f
    else:
        with path.open(encoding="utf-8", errors="replace") as f:
            yield from f

def valid_ips(line):
    found = []
    for value in ip_re.findall(line):
        try:
            ip = str(ipaddress.ip_address(value))
            if ip not in found:
                found.append(ip)
        except ValueError:
            pass
    return found

total_auth = 0
total_connection = 0
auth_with_ip = 0

print("===== LOG FILE SUMMARY =====")

for path in files:
    count_auth = 0
    count_connection = 0
    count_auth_ip = 0

    for line in lines(path):
        if auth_re.search(line):
            count_auth += 1
            total_auth += 1
            if valid_ips(line):
                count_auth_ip += 1
                auth_with_ip += 1

        if "connection received:" in line.lower():
            count_connection += 1
            total_connection += 1

    print({
        "file": path.name,
        "auth_failures": count_auth,
        "auth_lines_with_ip": count_auth_ip,
        "connection_received": count_connection
    })

print("===== TOTAL =====")
print({
    "auth_failures": total_auth,
    "auth_lines_with_ip": auth_with_ip,
    "connection_received": total_connection
})
PY
