# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.3 Adding the Dedicated Rules
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 4 in this part

pct exec 109 -- bash -c '
set -e

python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/etc/postgresql/17/main/pg_hba.conf")
s = p.read_text()

marker = "# BEGIN WAZUH COLLECTOR ACCESS"

if marker in s:
    raise SystemExit("ERROR: Wazuh rules already exist; no changes made.")

rules = """# BEGIN WAZUH COLLECTOR ACCESS
local   all                 wazuh_collector                         reject
hostssl security_workbench  wazuh_collector  192.168.0.220/32        scram-sha-256
host    all                 wazuh_collector  0.0.0.0/0               reject
host    all                 wazuh_collector  ::/0                    reject
# END WAZUH COLLECTOR ACCESS

"""

p.write_text(rules + s)
PY

echo "===== NEW HBA RULES ====="
sed -n "1,12p" /etc/postgresql/17/main/pg_hba.conf

echo
echo "===== FILE PERMISSIONS ====="
stat -c "%U:%G %a %n" /etc/postgresql/17/main/pg_hba.conf
'
