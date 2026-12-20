# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 1: Improving Shutdown Handling
# Section: 1.3 Checking the Shutdown Handling
# Run on: security-core VM 220 (root)
# Script 7 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")
tree = ast.parse(source)

run_func = next(
    node for node in tree.body
    if isinstance(node, ast.FunctionDef) and node.name == "run"
)

finally_node = next(
    node for node in ast.walk(run_func)
    if isinstance(node, ast.Try) and node.finalbody
)

finally_source = ast.get_source_segment(source, finally_node)

assert finally_source is not None
assert "handle.close()" in finally_source
assert "connection.close()" in finally_source
assert "Alert file close failed" in finally_source
assert "PostgreSQL connection close failed" in finally_source

print("HANDLE CLOSE PROTECTED: PASS")
print("CONNECTION CLOSE PROTECTED: PASS")
print("BOTH CLEANUP PATHS PRESENT: PASS")
PY
