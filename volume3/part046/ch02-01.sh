# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 2: Checking the Rule Definitions
# Section: 2.1 Rule Descriptions and Classification Conditions
# Run on: VM 220
# Script 1 of chapter 2 in this part

echo "===== WAZUH RULE DEFINITIONS (METADATA ONLY) ====="

python3 - <<'PY'
import os
import xml.etree.ElementTree as ET
from collections import defaultdict

targets = {"5501", "5502", "100103", "87203", "5715", "5402"}
roots = [
    "/var/ossec/ruleset/rules",
    "/var/ossec/etc/rules",
]

safe_tags = {
    "description",
    "group",
    "if_sid",
    "if_group",
    "if_matched_sid",
    "if_matched_group",
    "if_level",
    "level",
    "frequency",
    "timeframe",
    "same_srcip",
    "same_user",
    "same_location",
    "same_field",
    "different_srcip",
    "different_user",
    "options",
}

found = defaultdict(list)
parse_errors = 0
files_scanned = 0

for base in roots:
    if not os.path.isdir(base):
        continue

    for directory, _, filenames in os.walk(base):
        for filename in filenames:
            if not filename.endswith(".xml"):
                continue

            path = os.path.join(directory, filename)
            files_scanned += 1

            try:
                root = ET.parse(path).getroot()
            except Exception:
                parse_errors += 1
                continue

            for rule in root.iter("rule"):
                rid = rule.get("id")
                if rid not in targets:
                    continue

                metadata = {
                    "file": filename,
                    "id": rid,
                    "attributes": {
                        k: v for k, v in rule.attrib.items()
                        if k in {"id", "level", "overwrite"}
                    },
                    "fields": [],
                }

                for child in rule:
                    if child.tag not in safe_tags:
                        continue

                    value = " ".join("".join(child.itertext()).split())
                    if value:
                        metadata["fields"].append(
                            (child.tag, value[:300])
                        )

                found[rid].append(metadata)

print(f"XML_FILES_SCANNED={files_scanned}")
print(f"XML_PARSE_ERRORS={parse_errors}")

for rid in sorted(targets, key=int):
    print(f"\n===== RULE ID {rid} =====")

    entries = found.get(rid, [])
    if not entries:
        print("DEFINITION=NOT_FOUND_IN_SCANNED_DIRECTORIES")
        continue

    for item in entries:
        print(f"FILE={item['file']}")
        print(f"ATTRIBUTES={item['attributes']}")
        for tag, value in item["fields"]:
            print(f"{tag.upper()}={value}")

print("\nRULE_REGEX_DISPLAYED=NO")
print("EVENT_DATA_DISPLAYED=NO")
print("COMMAND_CONTENT_DISPLAYED=NO")
PY
