# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 2: Checking the Rule Definitions
# Section: 2.2 Location of the Rule Files
# Run on: VM 220
# Script 2 of chapter 2 in this part

echo "===== WAZUH RULE FILE LOCATIONS ====="

python3 - <<'PY'
import os
import re
import xml.etree.ElementTree as ET

targets = {"5402", "100103"}
roots = [
    "/var/ossec/etc",
    "/var/ossec/ruleset/rules",
]

seen = set()
parse_errors = []
matches = []

for base in roots:
    print(f"\nROOT={base} EXISTS={os.path.isdir(base)}")
    if not os.path.isdir(base):
        continue

    for directory, _, files in os.walk(base):
        for name in files:
            if not name.endswith(".xml"):
                continue

            path = os.path.join(directory, name)
            if path in seen:
                continue
            seen.add(path)

            try:
                root = ET.parse(path).getroot()
                for rule in root.iter("rule"):
                    rid = rule.get("id")
                    if rid in targets:
                        matches.append((rid, path, "XML_PARSED"))
            except Exception as e:
                parse_errors.append((path, type(e).__name__))

                # Malformed XML: search only for target rule ID markers.
                # Do not print any rule contents or matching lines.
                try:
                    with open(path, encoding="utf-8", errors="replace") as f:
                        for line_no, line in enumerate(f, 1):
                            for rid in targets:
                                if re.search(
                                    r'<rule\b[^>]*\bid=["\']'
                                    + re.escape(rid)
                                    + r'["\']',
                                    line
                                ):
                                    matches.append(
                                        (rid, path, f"LINE_{line_no}_XML_PARSE_FAILED")
                                    )
                except OSError:
                    pass

print("\n===== TARGET RULE FILE MATCHES =====")
for rid, path, status in sorted(matches):
    print(f"RULE_ID={rid} FILE={path} STATUS={status}")

if not matches:
    print("TARGET_RULE_FILES=NOT_FOUND")

print("\n===== XML PARSE ERROR FILE SUMMARY =====")
print(f"PARSE_ERROR_FILE_COUNT={len(parse_errors)}")
for path, error in parse_errors:
    print(f"FILE={path} ERROR_TYPE={error}")

print("\nRULE_CONTENT_DISPLAYED=NO")
print("EVENT_DATA_DISPLAYED=NO")
PY
