# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 3: Notification Registration and Rollback
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a test verifying that enqueue follows the caller's rollback
# Changes: only the shadow's tests/test_notification_outbox.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_outbox.py \
  /var/tmp/test_notification_outbox.py.before_enqueue_rollback

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox.py")
source = path.read_text()

anchor = '''    def test_enqueue_is_idempotent(self):
        self.assertTrue(self.enqueue())
        self.assertFalse(self.enqueue())
        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM notification_outbox"
            ).fetchone()[0]
        self.assertEqual(count, 1)
'''

addition = anchor + '''
    def test_enqueue_respects_caller_rollback(self):
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute("BEGIN")
            inserted = enqueue_dependency_transition(
                conn,
                {"dependency": "ollama", "from": "up", "to": "down"},
                self.now,
            )
            self.assertTrue(inserted)
            self.assertTrue(conn.in_transaction)
            conn.rollback()
        finally:
            conn.close()

        with sqlite3.connect(self.db_path) as check:
            count = check.execute(
                "SELECT COUNT(*) FROM notification_outbox"
            ).fetchone()[0]

        self.assertEqual(count, 0)
'''

if source.count(anchor) != 1:
    raise SystemExit("Expected test insertion point was not unique; no change made")

path.write_text(source.replace(anchor, addition, 1))
print("Added exactly one rollback test.")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_notification_outbox.py
