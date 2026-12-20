# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 1: Restoring the Production Tests
# Section: 1.3 Fixing the Outbox Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: safely check and repair the patch import in the Outbox tests and run the 17
# Changes: only the shadow's tests/test_notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

import_line = "from unittest.mock import patch"

if import_line not in source.splitlines():
    anchor = "from pathlib import Path\n"
    if source.count(anchor) != 1:
        raise SystemExit("ERROR: import insertion point is ambiguous")

    source = source.replace(
        anchor,
        anchor + import_line + "\n",
        1,
    )

# Verify syntax and imports before writing
ast.parse(source)

if source.splitlines().count(import_line) != 1:
    raise SystemExit("ERROR: patch import count is not exactly one")

# Verify that the 17 test methods exist
tree = ast.parse(source)
tests = [
    node.name
    for cls in tree.body
    if isinstance(cls, ast.ClassDef)
    for node in cls.body
    if isinstance(node, ast.FunctionDef)
    and node.name.startswith("test_")
]

if len(tests) != 17 or len(set(tests)) != 17:
    raise SystemExit(
        f"ERROR: expected 17 unique tests, found {len(tests)}"
    )

path.write_text(source)
print("OUTBOX_TEST_SOURCE_VALIDATED")
print(f"TEST_COUNT={len(tests)}")
PY

if [ $? -ne 0 ]; then
    echo "Repair aborted"
    exit 1
fi

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_outbox -v
