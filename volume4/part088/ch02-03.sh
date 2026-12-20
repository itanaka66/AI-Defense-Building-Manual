# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 2: Building the Outbox
# Section: 2.2 Making the State Change and Outbox Registration One
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox_integration.py")
source = path.read_text()

old = '''        self.assertEqual(state, ("up", 0))
        self.assertEqual(history_count, 3)
'''
new = '''        # The first failure committed; only the second transaction rolled back.
        self.assertEqual(state, ("up", 1))
        self.assertEqual(history_count, 6)
'''
if old not in source:
    raise SystemExit("Expected assertions not found")

path.write_text(source.replace(old, new, 1))
PY

echo "===== OUTBOX AND INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
