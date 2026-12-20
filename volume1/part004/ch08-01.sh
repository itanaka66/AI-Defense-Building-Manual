# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 8: Overall Verification of the Test Version
# Section: 8.1 Safety on Import and the Production State
# Run on: security-core VM 220 (root)
# Script 1 of chapter 8 in this part

python3 - <<'PY'
import ast
import importlib.util
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")

source = path.read_text(encoding="utf-8")
ast.parse(source)
print("AST SYNTAX: PASS")

spec = importlib.util.spec_from_file_location(
    "collector_import_safety_test",
    str(path),
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

print("IMPORT WITHOUT RUN: PASS")
print("TEST MODULE:", module.__name__)
PY
