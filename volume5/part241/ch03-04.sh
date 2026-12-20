# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 241 — Chapter 3: The Old Snapshot Tests
# Run on: LXC401
# Script 4 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import ast
import os
import stat
import tempfile
from pathlib import Path

path = Path("test_firewall_inspect_snapshot.py")
source = path.read_text()
backup = path.with_name(path.name + ".pre-expiry-901-fix")

if backup.exists():
    raise SystemExit("ABORT_BACKUP_ALREADY_EXISTS")

old = '''    def test_element_expiry_greater_than_timeout_is_rejected(self):
        items = base_items(
            set_present=True,
            target_present=True,
            expires=121,
            drop_present=True,
        )
'''
new = '''    def test_element_expiry_greater_than_timeout_is_rejected(self):
        items = base_items(
            set_present=True,
            target_present=True,
            expires=901,
            drop_present=True,
        )
'''
if source.count(old) != 1:
    raise SystemExit("ABORT_EXPECTED_TEST_BLOCK_NOT_UNIQUE")

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))
mode = stat.S_IMODE(path.stat().st_mode)
backup.write_text(source)
os.chmod(backup, mode)

fd, temporary = tempfile.mkstemp(
    prefix=path.name + ".", suffix=".tmp", dir=str(path.parent)
)
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temporary, mode)
    ast.parse(Path(temporary).read_text(), filename=str(path))
    os.replace(temporary, path)
except Exception:
    if os.path.exists(temporary):
        os.unlink(temporary)
    raise

print("TEST_FIX_APPLIED")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
PY
