# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 1: The Command
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("app/cli/firewall_inspect_worker.py")
source = path.read_text()
old = "from app.services.firewall_inspect_evidence import TEST_VERIFIER_CONFIG"
new = "from app.services.firewall_inspect_evidence import TEST_INSPECT_VERIFIER_CONFIG as TEST_VERIFIER_CONFIG"

assert source.count(old) == 1, "expected import occurrence mismatch"
backup = path.with_name(path.name + ".bak-verifier-import")
assert not backup.exists(), f"backup already exists: {backup}"
backup.write_text(source)
updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(path))
tmp = path.with_name(path.name + ".tmp")
tmp.write_text(updated)
os.replace(tmp, path)
print("BACKUP_CREATED", backup)
print("VERIFIER_CONFIG_IMPORT_FIXED")
print("AST_PARSE_PASS")
PY
