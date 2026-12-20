# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 2: Checking the Rule Definitions
# Section: 2.4 Definitions of the Local Rules
# Run on: VM 220
# Script 4 of chapter 2 in this part

echo "===== EXACT WAZUH RULE METADATA ====="

python3 - <<'PY'
import re

targets = {"100100", "100103", "5402"}
files = {
    "/var/ossec/etc/rules/local_rules.xml",
    "/var/ossec/ruleset/rules/0020-syslog_rules.xml",
}

for path in sorted(files):
    text = open(path, encoding="utf-8", errors="replace").read()

    print(f"\nFILE={path}")

    for rid in sorted(targets):
        pattern = (
            r'<rule\b(?=[^>]*\bid=["\']'
            + re.escape(rid)
            + r'["\'])[^>]*>.*?</rule>'
        )
        matches = list(re.finditer(pattern, text, re.S))

        for index, match in enumerate(matches, 1):
            block = match.group(0)
            opening = re.search(r'<rule\b([^>]*)>', block)
            attrs = opening.group(1) if opening else "UNKNOWN"

            print(f"\nRULE_ID={rid} OCCURRENCE={index}")
            print(f"ATTRIBUTES={attrs}")

            for tag in (
                "if_sid", "if_group", "if_level",
                "level", "description", "group",
                "frequency", "timeframe"
            ):
                values = re.findall(
                    rf'<{tag}\b[^>]*>(.*?)</{tag}>',
                    block,
                    re.S
                )
                for value in values:
                    value = " ".join(value.split())
                    print(f"{tag.upper()}={value[:250]}")

        if not matches:
            print(f"RULE_ID={rid} NOT_FOUND_IN_THIS_FILE")

print("\nREGEX_CONDITIONS=NOT_DISPLAYED")
print("EVENT_CONTENT=NOT_DISPLAYED")
PY
