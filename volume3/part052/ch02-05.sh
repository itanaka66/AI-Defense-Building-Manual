# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 2: Investigating the 502
# Section: 2.5 Imported Modules
# Run on: VM 220
# Script 5 of chapter 2 in this part

echo "===== VM220: RELAY IMPORT DEPENDENCY AUDIT ====="

cd /opt/ai-defense-relay

echo
echo "--- First 55 lines of relay.py ---"
sed -n '1,55p' relay.py

echo
echo "--- AST import inventory ---"
python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

imports = set()

for node in ast.walk(tree):
    if isinstance(node, ast.Import):
        for item in node.names:
            imports.add(item.name.split(".")[0])
    elif isinstance(node, ast.ImportFrom) and node.module:
        imports.add(node.module.split(".")[0])

print("IMPORTED_MODULES =", sorted(imports))
print("RE_IMPORTED =", "re" in imports)
print("SOURCE_SYNTAX=PASS")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIALS_DISPLAYED=NO"
