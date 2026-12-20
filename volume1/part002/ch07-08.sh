# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.7 Discarding the PID-to-IP Mapping Right After Use
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 7 in this part

pct exec 109 -- bash -c '
set -e

python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/tmp/postgresql-wazuh-filter-ip.py")
lines = p.read_text().splitlines()

start = next(
    i for i, line in enumerate(lines)
    if line.strip() == "connection = connections.get(pid)"
)

if lines[start + 1].strip() != "if connection:":
    raise SystemExit("Unexpected filter structure; aborted")

lines[start] = "        connection = connections.pop(pid, None)"

p.write_text("\n".join(lines) + "\n")
PY

python3 -m py_compile /tmp/postgresql-wazuh-filter-ip.py

echo "===== UPDATED AUTH BLOCK ====="
grep -n -A 12 -B 2 "AUTH_FAILURE.search" \
  /tmp/postgresql-wazuh-filter-ip.py

echo
echo "===== SYNTAX CHECK ====="
echo "PASS"
'
