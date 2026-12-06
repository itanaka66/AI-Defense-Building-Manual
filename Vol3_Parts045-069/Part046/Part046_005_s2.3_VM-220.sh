echo "===== WAZUH ANALYSISD CONFIG TEST ====="
/var/ossec/bin/wazuh-analysisd -t
RESULT=$?
echo "ANALYSISD_TEST_EXIT_CODE=$RESULT"

echo
echo "===== LOCAL RULE 100103 METADATA ====="
python3 - <<'PY'
import re

path = "/var/ossec/etc/rules/local_rules.xml"
lines = open(path, encoding="utf-8", errors="replace").readlines()

start = None
for i, line in enumerate(lines):
    if re.search(r'<rule\b[^>]*\bid=["\']100103["\']', line):
        start = i
        break

if start is None:
    print("RULE_100103=NOT_FOUND")
else:
    block = "".join(lines[start:start+80])
    match = re.search(r'<rule\b([^>]*)>', block)
    print(f"RULE_LINE={start+1}")
    print(f"ATTRIBUTES={match.group(1) if match else 'NOT_PARSED'}")

    for tag in ("if_sid", "if_group", "if_level", "level",
                "description", "group", "frequency", "timeframe"):
        values = re.findall(
            rf'<{tag}\b[^>]*>(.*?)</{tag}>',
            block,
            flags=re.S
        )
        for value in values:
            value = " ".join(value.split())
            print(f"{tag.upper()}={value[:250]}")

    print("REGEX_AND_MATCH_CONDITIONS=NOT_DISPLAYED")
PY

echo
echo "===== LOCAL RULE FILE XML PARSER DIAGNOSTIC ====="
python3 - <<'PY'
import xml.etree.ElementTree as ET

for path in (
    "/var/ossec/etc/rules/local_rules.xml",
    "/var/ossec/ruleset/rules/0020-syslog_rules.xml",
):
    try:
        ET.parse(path)
        print(f"{path}: PYTHON_XML_PARSE=OK")
    except ET.ParseError as e:
        print(f"{path}: PYTHON_XML_PARSE_ERROR={e}")
PY
