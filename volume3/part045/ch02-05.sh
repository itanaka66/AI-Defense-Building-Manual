# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 2: Finding Where the Configuration File Is Broken
# Section: 2.4 Contents of the Added Block
# Run on: pve
# Script 5 of chapter 2 in this part

echo "===== VM220: EXTRA LOCALFILE INPUTS (SAFE FIELDS ONLY) ====="
qm guest exec 220 -- /usr/bin/python3 -c '
import re
p="/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8") as f:
    lines=f.readlines()

for start,end in [(324,327),(329,332),(334,337)]:
    block="".join(lines[start-1:end])
    fmt=re.search(r"<log_format>\s*(.*?)\s*</log_format>",block,re.S)
    loc=re.search(r"<location>\s*(.*?)\s*</location>",block,re.S)
    print("BLOCK_LINES=%d-%d" % (start,end))
    print("LOG_FORMAT=%s" % (fmt.group(1).strip() if fmt else "NOT_FOUND"))
    print("LOCATION=%s" % (loc.group(1).strip() if loc else "NOT_FOUND"))
'
