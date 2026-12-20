# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.1 The Overall Structure of the Test Version
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")
tree = ast.parse(source)

print("=== FUNCTIONS ===")
for node in tree.body:
    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        print(
            f"{node.lineno:4}-{node.end_lineno:4} "
            f"{node.name}"
        )

print()
print("=== GLOBAL CONSTANTS ===")
for node in tree.body:
    if isinstance(node, ast.Assign):
        names = [
            target.id
            for target in node.targets
            if isinstance(target, ast.Name)
        ]
        if names:
            print(f"{node.lineno:4} {', '.join(names)}")
PY
