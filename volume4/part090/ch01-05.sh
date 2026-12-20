# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.3 Integration Tests
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager
set -e

echo "===== CREATE WORKER INTEGRATION TESTS ====="
cat > tests/test_notification_worker.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker


class TestNotificationWorker(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.db = Path(self.tmp.name) / "test.db"
        initialize_notification_outbox(self.db)

        with sqlite3.connect(self.db) as conn:
            enqueue_dependency_transition(
                conn,
                {"dependency": "ollama", "from": "up", "to": "down"},
                "2026-11-27T12:00:00+00:00",
            )

        self.settings = patch(
            "app.services.notification_worker.settings"
        )
        self.cfg = self.settings.start()
        self.cfg.smtp_enabled = True
        self.cfg.smtp_host = "192.168.0.155"
        self.cfg.smtp_port = 587
        self.cfg.smtp_from = "aidm@example.test"
        self.cfg.smtp_to = "ops@example.test"
        self.cfg.smtp_username = None
        self.cfg.smtp_password = None
        self.cfg.smtp_timeout_seconds = 15

    def tearDown(self):
        self.settings.stop()
        self.tmp.cleanup()

    def row(self):
        with sqlite3.connect(self.db) as conn:
            conn.row_factory = sqlite3.Row
            return dict(conn.execute(
                "SELECT * FROM notification_outbox"
            ).fetchone())

    @patch("app.services.notification_worker.send_notification")
    def test_success_marks_event_sent(self, send):
        result = run_notification_worker(self.db)
        self.assertEqual(result["sent"], 1)
        self.assertEqual(result["failed"], 0)
        self.assertEqual(self.row()["status"], "sent")
        self.assertIsNone(self.row()["lease_token"])
        send.assert_called_once()

    @patch("app.services.notification_worker.send_notification")
    def test_failure_schedules_retry_without_leaking_error(self, send):
        send.side_effect = RuntimeError("sensitive server response")
        result = run_notification_worker(self.db)
        row = self.row()

        self.assertEqual(result["failed"], 1)
        self.assertEqual(row["status"], "pending")
        self.assertEqual(row["attempts"], 1)
        self.assertEqual(row["last_error"], "smtp_runtimeerror")
        self.assertNotIn("sensitive", row["last_error"])
        self.assertIsNone(row["lease_token"])

    def test_disabled_does_not_open_database(self):
        self.cfg.smtp_enabled = False
        missing_db = Path(self.tmp.name) / "not-created.db"

        result = run_notification_worker(missing_db)

        self.assertEqual(result["status"], "disabled")
        self.assertFalse(missing_db.exists())

    def test_missing_addresses_does_not_claim_events(self):
        self.cfg.smtp_to = None

        result = run_notification_worker(self.db)

        self.assertEqual(result["status"], "configuration_error")
        self.assertEqual(self.row()["status"], "pending")
        self.assertEqual(self.row()["attempts"], 0)

    @patch("app.services.notification_worker.send_notification")
    def test_empty_outbox_sends_nothing(self, send):
        with sqlite3.connect(self.db) as conn:
            conn.execute("DELETE FROM notification_outbox")

        result = run_notification_worker(self.db)

        self.assertEqual(result["claimed"], 0)
        self.assertEqual(result["sent"], 0)
        send.assert_not_called()


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== RUN WORKER INTEGRATION TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_notification_worker -v

echo
echo "===== RUN SMTP AND OUTBOX TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
