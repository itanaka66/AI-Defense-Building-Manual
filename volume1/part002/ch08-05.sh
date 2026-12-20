# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.4 Changing the Correlation Rule to Work per Source IP
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 8 in this part

qm guest exec 220 -- bash -c '
set -e

RULE=/var/ossec/etc/rules/local_rules.xml
BACKUP="${RULE}.backup-sameip-$(date +%Y%m%d-%H%M%S)"

cp -a "$RULE" "$BACKUP"

python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/var/ossec/etc/rules/local_rules.xml")
s = p.read_text()

old = """    <if_matched_sid>100101</if_matched_sid>
    <description>PostgreSQL: Multiple authentication failures from the same agent within 60 seconds.</description>"""

new = """    <if_matched_sid>100101</if_matched_sid>
    <same_source_ip />
    <description>PostgreSQL: 5 authentication failures from the same source IP within 60 seconds.</description>"""

if s.count(old) != 1:
    raise SystemExit("FAIL: Expected rule block not found exactly once")

p.write_text(s.replace(old, new, 1))
PY

echo "===== UPDATED RULE ====="
grep -n -A 10 -B 2 "100106" "$RULE"

echo
echo "===== BACKUP ====="
echo "$BACKUP"

echo
echo "===== RULE VALIDATION ====="
/var/ossec/bin/wazuh-analysisd -t
'
