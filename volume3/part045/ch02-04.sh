# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 2: Finding Where the Configuration File Is Broken
# Section: 2.4 Contents of the Added Block
# Run on: pve
# Script 4 of chapter 2 in this part

echo "===== VM220: OSSEC CONFIG EXTRA BLOCK TAGS ====="
qm guest exec 220 -- /usr/bin/python3 -c '
import re
p="/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8") as f:
    lines=f.readlines()
for i,line in enumerate(lines[322:],323):
    tags=re.findall(r"</?([A-Za-z_][A-Za-z0-9_.:-]*)\b",line)
    if tags:
        print(i, tags)
    elif line.strip():
        print(i, "CONTENT_PRESENT")
'
