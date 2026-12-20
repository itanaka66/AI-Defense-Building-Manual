# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 241 — Chapter 2: Set Identification
# Run on: LXC401
# Script 1 of chapter 2 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("firewall_nftables.py")
source = path.read_text()
old = '''        if isinstance(entry, dict):
            if entry.get("name") == SET:
                sets.append(entry)
'''
new = '''        if isinstance(entry, dict):
            if (
                entry.get("family") == FAMILY
                and entry.get("table") == TABLE
                and entry.get("name") == SET
            ):
                sets.append(entry)
'''
count = source.count(old)
if count != 1:
    raise SystemExit(f"PATCH_ABORT: expected 1 occurrence, found {count}")

updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))

backup = path.with_name(path.name + ".pre-set-identity-fix")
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

print("PATCH_APPLIED")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
print(f"UPDATED_BYTES={path.stat().st_size}")
PY
