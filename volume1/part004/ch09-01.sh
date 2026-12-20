# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 9: Exception Handling for File Operations and Final Checks
# Section: 9.1 Listing the File Operations
# Run on: security-core VM 220 (root)
# Script 1 of chapter 9 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

targets = {
    "stat", "open", "fstat", "close",
    "seek", "tell", "readline"
}

for node in ast.walk(tree):
    if isinstance(node, ast.Call):
        func = node.func
        name = None

        if isinstance(func, ast.Attribute):
            name = func.attr
        elif isinstance(func, ast.Name):
            name = func.id

        if name in targets:
            print(
                f"line={node.lineno} "
                f"operation={name}"
            )
PY
