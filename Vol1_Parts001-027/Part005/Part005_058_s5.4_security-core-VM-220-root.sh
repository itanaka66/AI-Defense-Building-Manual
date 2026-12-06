python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''def parse_timestamp(value):
    if not isinstance(value, str):
        raise ValueError("invalid timestamp")

    result = datetime.fromisoformat(
'''

new = '''def parse_timestamp(value):
    if not isinstance(value, str) or not value or len(value) > 64:
        raise ValueError("invalid timestamp")

    result = datetime.fromisoformat(
'''

if source.count(old) != 1:
    raise SystemExit("ERROR: timestamp target not unique; no changes made")

path.write_text(source.replace(old, new, 1), encoding="utf-8")
print("Timestamp length limit added: 64 characters")
PY
