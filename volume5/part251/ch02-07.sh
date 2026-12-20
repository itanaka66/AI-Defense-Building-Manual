# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
old = '''    @patch.object(transport, "_connection")
    @patch.object(transport.subprocess, "run")
    def test_explicit_db_path_never_uses_default_database_connection(self):
'''
new = '''    def test_explicit_db_path_never_uses_default_database_connection(self):
'''
if source.count(old) != 1:
    raise SystemExit(f"ABORT: expected exactly one misplaced decorator block, found {source.count(old)}")
updated = source.replace(old, new)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-remove-misplaced-decorators")
if backup.exists():
    raise SystemExit(f"ABORT: backup already exists: {backup}")
backup.write_text(source)
os.chmod(backup, path.stat().st_mode)

temporary = path.with_name(path.name + ".tmp")
temporary.write_text(updated)
os.chmod(temporary, path.stat().st_mode)
os.replace(temporary, path)

ast.parse(path.read_text())
print("BACKUP_CREATED", backup)
print("MISPLACED_DECORATORS_REMOVED 2")
print("AST_PARSE_PASS")
PY
