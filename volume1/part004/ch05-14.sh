# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.6 Checking the Structure
# Run on: security-core VM 220 (root)
# Script 14 of chapter 5 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

tree = ast.parse(source, filename=str(path))

functions = {
    node.name
    for node in ast.walk(tree)
    if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef))
}

required = {
    "safe_integer",
    "safe_text",
    "safe_string_list",
    "safe_mitre",
    "read_alert_line",
    "run",
    "process_line",
    "save_state",
}

missing = required - functions

assert not missing, f"Missing functions: {sorted(missing)}"

print("PYTHON SYNTAX: PASS")
print("REQUIRED FUNCTIONS: PASS")
print("FUNCTION COUNT:", len(functions))
print("TEST FILE SIZE:", len(source.encode("utf-8")))
PY
