# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.6 Removing the Deprecated Setting
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 6 in this part

qm guest exec 220 -- bash -c '
python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/var/ossec/etc/rules/local_rules.xml")
s = p.read_text()

old = """    <if_matched_sid>100101</if_matched_sid>
    <same_agent />
"""

new = """    <if_matched_sid>100101</if_matched_sid>
"""

if s.count(old) != 1:
    raise SystemExit("STOP: Expected rule block not found exactly once")

p.write_text(s.replace(old, new, 1))
print("PASS: Deprecated same_agent removed")
PY

echo
echo "===== CORRELATION RULE ====="
grep -n -A 9 -B 2 "id=\"100106\"" \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "===== WAZUH RULE VALIDATION ====="
/var/ossec/bin/wazuh-analysisd -t
'
