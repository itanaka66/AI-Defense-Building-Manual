# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 21 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_inspect_evidence_store.py")
source = path.read_text()
old = "        self.key_patch.stop()\n"
assert source.count(old) == 1, f"expected 1 occurrence, got {source.count(old)}"
updated = source.replace(old, "", 1)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-remove-stale-key-patch-stop")
if backup.exists():
    raise SystemExit(f"ABORT backup exists: {backup}")
shutil.copy2(path, backup)

fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)
except Exception:
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("STALE_KEY_PATCH_TEARDOWN_REMOVED")
print("AST_PARSE_PASS")
PY
