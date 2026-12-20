# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 2: Dependency Monitoring Tests
# Section: 2.1 Monitoring and History Integration
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the 3 dependency monitoring integration tests to the shadow
# Changes: only the shadow's tests/test_dependency_monitor_history_integration.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

source_path = Path(
    "/opt/ai-defense-manager/tests/test_dependency_monitor_history_integration.py"
)
target_path = Path(
    "tests/test_dependency_monitor_history_integration.py"
)

if target_path.exists():
    raise SystemExit("Target already exists; refusing to overwrite")

source = source_path.read_text()
header, separator, body = source.partition(
    "class TestDependencyMonitorHistoryIntegration"
)

if not separator:
    raise SystemExit("Expected test class was not found")

if "import sqlite3" not in header:
    header = header.replace(
        "import tempfile\n",
        "import sqlite3\nimport tempfile\n",
        1,
    )

if "import sqlite3" not in header:
    raise SystemExit("sqlite3 import validation failed")

target_path.write_text(header + separator + body)
print(f"Created {target_path}")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_dependency_monitor_history_integration.py
