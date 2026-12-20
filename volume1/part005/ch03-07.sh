# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 3: Exception Handling for stat()
# Section: 3.3 Checking the Fix
# Run on: security-core VM 220 (root)
# Script 7 of chapter 3 in this part

python3 - <<'PY'
import ast
from pathlib import Path

source = Path(
    "/tmp/wazuh-collector-hardening-test.py"
).read_text()

tree = ast.parse(source)
run = next(
    n for n in tree.body
    if isinstance(n, ast.FunctionDef) and n.name == "run"
)

checks = {
    "stat_calls": source.count("current_stat = ALERT_FILE.stat()") == 2,
    "oserror_handlers": source.count("except OSError as error:") >= 3,
    "stat_error_log": source.count(
        '"Failed to stat alerts.json: %s"'
    ) == 2,
}

for name, passed in checks.items():
    print(f"{name}: {'PASS' if passed else 'FAIL'}")

if not all(checks.values()):
    raise SystemExit(1)
PY
