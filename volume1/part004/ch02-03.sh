# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 2: The Test Copy and Stronger Input Validation
# Section: 2.2 Improving Input Validation
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

start = source.index("def safe_integer(")
end = source.index("\ndef extract_event(", start)

replacement = '''def safe_integer(value, minimum, maximum):
    if isinstance(value, bool):
        return None

    if isinstance(value, int):
        number = value
    elif isinstance(value, str):
        if not value or not value.isascii() or not value.isdecimal():
            return None
        if len(value) > 20:
            return None
        number = int(value)
    else:
        return None

    if minimum <= number <= maximum:
        return number

    return None


def safe_ip(value):
    if not isinstance(value, str):
        return None

    try:
        return str(ipaddress.ip_address(value))
    except ValueError:
        return None


def safe_text(value, limit=4096):
    if not isinstance(value, str):
        return None

    value = "".join(
        char for char in value
        if char >= " " and char != "\\\\x7f"
    )

    value = value.strip()

    if not value:
        return None

    return value[:limit]


def safe_string_list(value, max_items=64, item_limit=256):
    if not isinstance(value, list):
        return []

    result = []

    for item in value[:max_items]:
        text = safe_text(item, item_limit)
        if text is not None:
            result.append(text)

    return result


def safe_mitre(value):
    if not isinstance(value, dict):
        return {}

    result = {}

    for key, max_items in (
        ("id", 32),
        ("tactic", 16),
        ("technique", 32),
    ):
        item = value.get(key)

        if isinstance(item, str):
            text = safe_text(item, 256)
            if text is not None:
                result[key] = text

        elif isinstance(item, list):
            cleaned = safe_string_list(
                item,
                max_items=max_items,
                item_limit=256,
            )
            if cleaned:
                result[key] = cleaned

    return result

'''

updated = source[:start] + replacement + source[end:]

old_groups = '''    groups = rule.get("groups", [])
    if not isinstance(groups, list):
        groups = []

    groups = [
        item[:256]
        for item in groups
        if isinstance(item, str)
    ]

    mitre_source = rule.get("mitre", {})
    mitre = {}

    if isinstance(mitre_source, dict):
        for key in ("id", "tactic", "technique"):
            value = mitre_source.get(key)
            if isinstance(value, (str, int, list)):
                mitre[key] = value
'''

new_groups = '''    groups = safe_string_list(
        rule.get("groups", []),
        max_items=64,
        item_limit=256,
    )

    mitre = safe_mitre(rule.get("mitre", {}))
'''

if old_groups not in updated:
    raise SystemExit("ERROR: Expected extraction block not found")

updated = updated.replace(old_groups, new_groups, 1)

if updated == source:
    raise SystemExit("ERROR: No changes made")

path.write_text(updated, encoding="utf-8")
print("Test copy updated successfully")
PY

python3 -m py_compile /tmp/wazuh-collector-hardening-test.py \
  && echo "Python syntax: PASS"
