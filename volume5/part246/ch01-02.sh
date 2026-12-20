# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 1: Creating the Module
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && test ! -e app/services/firewall_inspect_evidence_store.py && cp -p app/services/.firewall_inspect_evidence_store.py.tmp.18142 app/services/firewall_inspect_evidence_store.py && venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("app/services/firewall_inspect_evidence_store.py")
source = path.read_text(encoding="utf-8")
ast.parse(source, filename=str(path))
compile(source, str(path), "exec")
print("STORE_FILE_CREATED")
print("AST_PARSE_PASS")
print("COMPILE_PASS")
print("LINES", len(source.splitlines()))
PY
