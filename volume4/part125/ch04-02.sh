# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 4: Behavior on Failure
# Section: 4.2 Stopping After SMTP Accepts but Before the DB Record
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a crash test after SMTP success and before the DB commit
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_worker.py")
source = path.read_text()

if "test_smtp_accepted_but_database_confirmation_crashes" in source:
    raise SystemExit("Crash-window test already exists")

if "import sqlite3\n" not in source:
    source = source.replace("import unittest\n", "import sqlite3\nimport tempfile\nimport unittest\n", 1)

if "from app.services import notification_worker, notification_outbox\n" not in source:
    source = source.replace(
        "from app.services import notification_worker\n",
        "from app.services import notification_worker, notification_outbox\n",
        1,
    )

test = r'''
    def test_smtp_accepted_but_database_confirmation_crashes(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "crash-window.db"
            now = "2026-11-29T12:00:00+00:00"

            notification_outbox.initialize_notification_outbox(db_path)
            conn = sqlite3.connect(str(db_path))
            try:
                inserted = notification_outbox.enqueue_dependency_transition(
                    conn,
                    {"dependency": "ollama", "from": "up", "to": "down"},
                    now,
                )
                self.assertTrue(inserted)
                conn.commit()
            finally:
                conn.close()

            with patch.object(notification_worker, "_now", return_value=now), \
                 patch.object(notification_worker, "send_notification") as send, \
                 patch.object(
                     notification_worker,
                     "mark_notification_sent",
                     side_effect=RuntimeError("simulated process crash"),
                 ):
                with self.assertRaisesRegex(RuntimeError, "simulated process crash"):
                    notification_worker.run_notification_worker(db_path, limit=1)

            send.assert_called_once()

            conn = sqlite3.connect(str(db_path))
            conn.row_factory = sqlite3.Row
            try:
                event = dict(conn.execute(
                    "SELECT * FROM notification_outbox WHERE id = 1"
                ).fetchone())
            finally:
                conn.close()

            self.assertEqual(event["status"], "sending")
            self.assertEqual(event["attempts"], 1)
            self.assertIsNotNone(event["lease_token"])
            self.assertEqual(event["lease_until"], "2026-11-29T12:03:00+00:00")

            reclaimed = notification_outbox.claim_due_notifications(
                db_path,
                "2026-11-29T12:03:00+00:00",
                limit=1,
                lease_seconds=180,
            )
            self.assertEqual(len(reclaimed), 1)
            self.assertEqual(reclaimed[0]["status"], "sending")
            self.assertEqual(reclaimed[0]["attempts"], 2)
            self.assertNotEqual(reclaimed[0]["lease_token"], event["lease_token"])

'''

marker = "\n\nif __name__"
index = source.rfind(marker)
if index < 0:
    raise SystemExit("Could not locate unittest main guard")

path.write_text(source[:index] + "\n" + test + source[index:])
print("SMTP_ACCEPTED_DB_CRASH_WINDOW_TEST_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker.TestNotificationWorker.test_smtp_accepted_but_database_confirmation_crashes -v
