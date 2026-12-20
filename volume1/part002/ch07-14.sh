# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.10 Checking Against the Actual Log Format
# Run on: the Proxmox host (root@pve)
# Script 14 of chapter 7 in this part

pct exec 109 -- bash -c '
python3 - <<'"'"'PY'"'"'
import importlib.util

path = "/tmp/postgresql-wazuh-filter-ip.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

count = 0

with open(
    "/var/log/postgresql/postgresql-17-main.log",
    encoding="utf-8",
    errors="replace"
) as f:
    for line in f:
        if " LOG:" not in line and " FATAL:" not in line:
            continue

        match = m.PREFIX.match(line)
        if not match:
            print("UNMATCHED:", line.rstrip()[:160])
            continue

        print(
            "MATCH:",
            "timestamp=", match.group("timestamp"),
            "pid=", match.group("pid"),
            "severity=", match.group("severity")
        )
        count += 1

        if count >= 10:
            break

print("MATCHED_LINES:", count)
PY
'
