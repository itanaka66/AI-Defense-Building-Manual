# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 2: Dependency Monitoring Tests
# Section: 2.2 The Monitoring Service
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the 3 dependency monitoring service tests to the shadow
# Changes: only the shadow's tests/test_dependency_monitor.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

source_path = Path(
    "/opt/ai-defense-manager/tests/test_dependency_monitor.py"
)
target_path = Path("tests/test_dependency_monitor.py")

if target_path.exists():
    raise SystemExit("Target already exists; refusing to overwrite")

source = source_path.read_text()
if "import unittest" not in source:
    source = "import unittest\n" + source

if "import unittest" not in source:
    raise SystemExit("unittest import validation failed")

target_path.write_text(source)
print(f"Created {target_path}")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_dependency_monitor.py
