# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 4: Making Authentication Common
# Section: 4.1 Combining the Bearer Processing
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/core/api_auth.py
# Purpose: check the file contents, ownership and syntax
# Read-only: no source, DB or service changes
# Use an AST check that does not create pycache

set -e
cd /var/tmp/ai-defense-manager-shadow

echo "===== FILE METADATA ====="
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' app/core/api_auth.py

echo
echo "===== SOURCE CONTENT ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== AST SYNTAX CHECK (NO BYTECODE WRITE) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("app/core/api_auth.py")
source = path.read_text(encoding="utf-8")
ast.parse(source, filename=str(path))
print("AUTH_REFACTOR_AST_SYNTAX_OK")
PY
