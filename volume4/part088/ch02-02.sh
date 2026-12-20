# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 2: Building the Outbox
# Section: 2.2 Making the State Change and Outbox Registration One
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox_integration.py")
source = path.read_text()

old = '''        record_dependency_check(
            db, self.healthy,
            checked_at="2026-11-27T12:00:00+00:00",
        )

        with self.assertRaises(sqlite3.OperationalError):
            record_dependency_check(
                db, self.failed,
                checked_at="2026-11-27T12:05:00+00:00",
                enqueue_notifications=True,
            )
            # The outbox table is intentionally absent.
'''
new = '''        record_dependency_check(
            db, self.healthy,
            checked_at="2026-11-27T12:00:00+00:00",
        )
        record_dependency_check(
            db, self.failed,
            checked_at="2026-11-27T12:05:00+00:00",
        )

        with self.assertRaises(sqlite3.OperationalError):
            record_dependency_check(
                db, self.failed,
                checked_at="2026-11-27T12:10:00+00:00",
                enqueue_notifications=True,
            )
            # The second failure triggers up -> down.
            # The outbox table is intentionally absent.
'''
if old not in source:
    raise SystemExit("Expected test block not found")

path.write_text(source.replace(old, new, 1))
PY

echo "===== OUTBOX AND INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
