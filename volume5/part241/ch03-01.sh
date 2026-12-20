# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 241 — Chapter 3: The Old Snapshot Tests
# Run on: LXC401
# Script 1 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("test_firewall_inspect_snapshot.py")
source = path.read_text()

replacements = [
    ("import firewall_inspect_snapshot as snapshot",
     "import firewall_nftables as snapshot"),
    ('{"elem": {"val": IP, "timeout": 120, "expires": expires}}',
     '{"elem": {"val": IP, "expires": expires}}'),
]
updated = source
for old, new in replacements:
    count = updated.count(old)
    if count != 1:
        raise SystemExit(f"PATCH_ABORT: expected one occurrence, found {count}: {old}")
    updated = updated.replace(old, new, 1)

ast.parse(updated, filename=str(path))
backup = path.with_name(path.name + ".pre-current-api")
if backup.exists():
    raise SystemExit(f"PATCH_ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())
    os.chmod(temp_name, path.stat().st_mode)
    ast.parse(Path(temp_name).read_text(), filename=str(path))
    os.replace(temp_name, path)
except Exception:
    if os.path.exists(temp_name):
        os.unlink(temp_name)
    raise

print("TEST_API_MIGRATION_APPLIED")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
print(f"UPDATED_BYTES={path.stat().st_size}")
PY
