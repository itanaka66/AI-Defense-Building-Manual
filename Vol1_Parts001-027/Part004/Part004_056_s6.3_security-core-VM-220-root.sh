cp -a /tmp/wazuh-collector-hardening-test.py \
  /tmp/wazuh-collector-hardening-test.py.backup-before-control-fix-20261118

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '        if char >= " " and char != "\\\\x7f"'
new = '        if char >= " " and not 0x7f <= ord(char) <= 0x9f'

count = source.count(old)

if count != 1:
    raise SystemExit(f"Expected exactly one target, found {count}")

path.write_text(
    source.replace(old, new, 1),
    encoding="utf-8",
)

print("TEST SCRIPT ONLY: UPDATED")
print("REPLACEMENTS:", count)
PY
