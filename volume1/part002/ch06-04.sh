# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.4 Adding the Correlation Rule
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 6 in this part

qm guest exec 220 -- bash -c '
python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/var/ossec/etc/rules/local_rules.xml")
s = p.read_text()

if "<rule id=\"100106\"" in s:
    raise SystemExit("STOP: Rule 100106 already exists")

anchor = """  <rule id="100102" level="10">"""

rule = """  <rule id="100106" level="12" frequency="5" timeframe="60">
    <if_matched_sid>100101</if_matched_sid>
    <same_agent />
    <description>PostgreSQL: Multiple authentication failures from the same agent within 60 seconds.</description>
    <mitre>
      <id>T1110</id>
    </mitre>
    <group>postgresql,authentication_failures,brute_force,</group>
  </rule>

"""

if s.count(anchor) != 1:
    raise SystemExit("STOP: Expected insertion point not found uniquely")

p.write_text(s.replace(anchor, rule + anchor, 1))
print("PASS: Rule 100106 added")
PY

echo
echo "===== NEW RULE ====="
grep -n -A 10 -B 2 "id=\"100106\"" \
  /var/ossec/etc/rules/local_rules.xml
'
