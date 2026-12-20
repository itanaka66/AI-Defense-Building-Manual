# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 2: Separating the Authorization DB
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("app/cli/firewall_authorization_transport.py")
source = path.read_text()
old = "result = send_pending_authorizations(limit=args.limit)"
new = "result = send_pending_authorizations(limit=args.limit, db_path=args.db_path)"

if source.count(old) != 1:
    raise SystemExit(f"ABORT: expected exactly one target, found {source.count(old)}")

updated = source.replace(old, new)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-db-path")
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
print("AUTHORIZATION_CLI_DB_PATH_PASSTHROUGH_ADDED")
print("AST_PARSE_PASS")
PY
