# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 2: Finding Where the Configuration File Is Broken
# Section: 2.2 Structure Around the Error
# Run on: pve
# Script 2 of chapter 2 in this part

echo "===== VM220: XML STRUCTURE AROUND PARSE ERROR ====="
qm guest exec 220 -- bash -lc '
python3 - <<'"'"'PY'"'"'
import re
p="/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8", errors="replace") as f:
    lines=f.readlines()

for n in range(315, min(len(lines), 335)+1):
    s=lines[n-1].strip()
    if not s or s.startswith("<!--"):
        continue
    tags=re.findall(r"<\s*/?\s*[A-Za-z_][\w:.-]*", s)
    if tags:
        print(f"{n}: TAGS={tags}")
    else:
        print(f"{n}: NON_TAG_LINE (content hidden)")
print("TOTAL_LINES=",len(lines))
PY
'

echo
echo "===== CT109: FILTER SERVICE EXECUTION METADATA ====="
pct exec 109 -- systemctl show postgresql-wazuh-filter.service \
  -p ExecStart \
  -p ExecStartPre \
  -p Restart \
  -p RestartUSec

echo
echo "===== CT109: FILTER SERVICE JOURNAL SUMMARY ====="
pct exec 109 -- journalctl -u postgresql-wazuh-filter.service \
  --since "2026-11-23 00:00:00" \
  --no-pager -o short-iso |
tail -30 |
sed -E 's/(password|token|secret|api[_-]?key)[=:][^ ]*/\1=[REDACTED]/Ig'
