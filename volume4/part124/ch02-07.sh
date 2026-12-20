# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 2: The Notification Outbox
# Section: 2.4 Checking as the Service User
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: check syntax without writing bytecode and run the notification tests
# Changes: none (shadow read and test run only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import ast
from pathlib import Path

for name in (
    "app/services/notification_outbox.py",
    "tests/test_notification_outbox.py",
):
    ast.parse(Path(name).read_text(), filename=name)
    print(f"SYNTAX_OK: {name}")
PY

if [ $? -ne 0 ]; then
  exit 1
fi

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox -v
