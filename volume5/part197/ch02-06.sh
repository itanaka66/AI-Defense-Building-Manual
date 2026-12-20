# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 2: Querying and Settling on VM 230
# Section: 2.2 Narrowing Exceptions and Rolling Back
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import hashlib
import os
import pathlib
import tempfile

p = pathlib.Path("app/services/firewall_claim_transport.py")
original = p.read_text()
backup = p.with_name(p.name + ".pre-sqlite-import")

if "import sqlite3\n" in original:
    raise SystemExit("SQLITE_IMPORT_ALREADY_PRESENT")
if original.count("import re\n") != 1:
    raise SystemExit("IMPORT_ANCHOR_INVALID")
if backup.exists():
    raise SystemExit("BACKUP_ALREADY_EXISTS")

updated = original.replace("import re\n", "import re\nimport sqlite3\n", 1)
ast.parse(updated)

backup.write_text(original)
os.chmod(backup, p.stat().st_mode & 0o777)

fd, temp_name = tempfile.mkstemp(prefix=p.name + ".", dir=str(p.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())
    ast.parse(pathlib.Path(temp_name).read_text())
    os.replace(temp_name, p)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("SOURCE_UPDATED")
print("BACKUP", backup)
print("SHA256", hashlib.sha256(p.read_bytes()).hexdigest())
print("AST_PARSE_PASS")
PY
