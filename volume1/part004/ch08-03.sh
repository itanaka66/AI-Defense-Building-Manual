# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 8: Overall Verification of the Test Version
# Section: 8.2 Listing the Functions and Checking run()
# Run on: security-core VM 220 (root)
# Script 3 of chapter 8 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

for node in tree.body:
    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        print(
            f"{node.name}: "
            f"lines {node.lineno}-{node.end_lineno}"
        )
PY
