# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 2: Finding Where the Configuration File Is Broken
# Section: 2.5 Checking from the Console
# Run on: VM 220
# Script 7 of chapter 2 in this part

python3 - <<'PY'
import re
import xml.etree.ElementTree as ET

p = "/var/ossec/etc/ossec.conf"
with open(p, encoding="utf-8") as f:
    content = f.read()

blocks = re.findall(
    r"<ossec_config\b[^>]*>.*?</ossec_config\s*>",
    content,
    flags=re.DOTALL
)

print(f"OSSEC_CONFIG_BLOCKS={len(blocks)}")

for block_no, block in enumerate(blocks, 1):
    print(f"\n===== BLOCK {block_no} =====")
    try:
        root = ET.fromstring(block)
    except ET.ParseError as e:
        print(f"PARSE_ERROR={e}")
        continue

    entries = root.findall("localfile")
    print(f"LOCALFILE_COUNT={len(entries)}")

    for i, entry in enumerate(entries, 1):
        fmt = entry.findtext("log_format")
        location = entry.findtext("location")
        child_tags = [child.tag for child in entry]
        print(
            f"LOCALFILE {i}: "
            f"FORMAT={fmt!r} "
            f"LOCATION={location!r} "
            f"CHILD_TAGS={child_tags}"
        )
PY
