# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 1: Notification Outbox Integration Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the Outbox integration tests to the shadow
# Changes: only the shadow's tests/test_notification_outbox_integration.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

source = Path(
    "/opt/ai-defense-manager/tests/test_notification_outbox_integration.py"
).read_text()

if "import sqlite3" not in source.split("class TestNotificationOutboxIntegration", 1)[0]:
    source = source.replace(
        "import tempfile\n",
        "import sqlite3\nimport tempfile\n",
        1,
    )

if "import sqlite3" not in source.split("class TestNotificationOutboxIntegration", 1)[0]:
    raise SystemExit("sqlite3 import validation failed")

target = Path("tests/test_notification_outbox_integration.py")
if target.exists():
    raise SystemExit("Target already exists; refusing to overwrite")

target.write_text(source)
print(f"Created {target}")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_notification_outbox_integration.py
