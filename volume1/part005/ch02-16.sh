# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.5 Checking the Replacement
# Run on: security-core VM 220 (root)
# Script 16 of chapter 2 in this part

python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/tmp/wazuh-collector-hardening-test.py")
source = p.read_text()
tree = ast.parse(source)

run = next(
    n for n in tree.body
    if isinstance(n, ast.FunctionDef) and n.name == "run"
)

calls = [
    n for n in ast.walk(run)
    if isinstance(n, ast.Call)
    and isinstance(n.func, ast.Name)
    and n.func.id == "safe_open_current_alert_file"
]

checks = {
    "two_rotation_calls": len(calls) == 2,
    "no_direct_rotation_open": (
        source.count('new_handle = ALERT_FILE.open("rb")') == 0
    ),
    "helper_defined_once": source.count(
        "def safe_open_current_alert_file():"
    ) == 1,
}

for name, passed in checks.items():
    print(f"{name}: {'PASS' if passed else 'FAIL'}")

if not all(checks.values()):
    raise SystemExit(1)
PY
