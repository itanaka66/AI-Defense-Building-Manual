# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.3 Removing Format Characters
# Run on: security-core VM 220 (root)
# Script 8 of chapter 5 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old_import = "import ipaddress\n"
new_import = "import ipaddress\nimport unicodedata\n"

old_call = '__import__("unicodedata").category(char)'
new_call = 'unicodedata.category(char)'

if source.count(old_import) != 1:
    raise SystemExit("ERROR: import target not unique")

if source.count(old_call) != 1:
    raise SystemExit("ERROR: Unicode call target not unique")

source = source.replace(old_import, new_import, 1)
source = source.replace(old_call, new_call, 1)

path.write_text(source, encoding="utf-8")
print("unicodedata import normalized")
PY
