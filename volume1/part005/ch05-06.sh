# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.3 Removing Format Characters
# Run on: security-core VM 220 (root)
# Script 6 of chapter 5 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''def safe_text(value, limit=4096):
    if not isinstance(value, str):
        return None

    value = "".join(
        char for char in value
        if char >= " " and not 0x7f <= ord(char) <= 0x9f
    )

    value = value.strip()

    if not value:
        return None

    return value[:limit]
'''

new = '''def safe_text(value, limit=4096):
    if not isinstance(value, str):
        return None

    value = "".join(
        char for char in value
        if (
            char >= " "
            and not 0x7f <= ord(char) <= 0x9f
            and __import__("unicodedata").category(char) != "Cf"
        )
    )

    value = value.strip()

    if not value:
        return None

    return value[:limit]
'''

if source.count(old) != 1:
    raise SystemExit("ERROR: safe_text target not unique; no changes made")

path.write_text(source.replace(old, new), encoding="utf-8")
print("safe_text updated in test copy only")
PY
