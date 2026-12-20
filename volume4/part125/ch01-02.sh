# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 1: Tests for the Worker and the CLI
# Section: 1.1 The Worker's Basic Paths
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create tests for the 3 basic paths of notification_worker
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > tests/test_notification_worker.py <<'PY'
import unittest
from pathlib import Path
from unittest.mock import patch

from app.services import notification_worker


class TestNotificationWorker(unittest.TestCase):
    def setUp(self):
        self.settings_patch = patch.multiple(
            notification_worker.settings,
            smtp_enabled=True,
            smtp_host="smtp.test.invalid",
            smtp_port=587,
            smtp_from="sender@example.invalid",
            smtp_to="recipient@example.invalid",
            smtp_username=None,
            smtp_password=None,
            smtp_timeout_seconds=15,
            smtp_tls_server_name=None,
        )
        self.settings_patch.start()

    def tearDown(self):
        self.settings_patch.stop()

    @patch.object(notification_worker, "mark_notification_sent", return_value=True)
    @patch.object(notification_worker, "send_notification")
    @patch.object(
        notification_worker,
        "claim_due_notifications",
        return_value=[{"id": 1, "lease_token": "lease-1"}],
    )
    def test_successful_send_is_confirmed(
        self, claim, send, mark_sent
    ):
        result = notification_worker.run_notification_worker(
            Path("/unused/test.db"), limit=1
        )

        self.assertEqual(result["status"], "ok")
        self.assertEqual(result["claimed"], 1)
        self.assertEqual(result["sent"], 1)
        self.assertEqual(result["failed"], 0)
        self.assertEqual(result["unconfirmed"], 0)
        send.assert_called_once()
        mark_sent.assert_called_once()

    @patch.object(notification_worker, "mark_notification_sent", return_value=False)
    @patch.object(notification_worker, "send_notification")
    @patch.object(
        notification_worker,
        "claim_due_notifications",
        return_value=[{"id": 1, "lease_token": "lease-1"}],
    )
    def test_successful_send_with_unconfirmed_database_update(
        self, claim, send, mark_sent
    ):
        result = notification_worker.run_notification_worker(
            Path("/unused/test.db"), limit=1
        )

        self.assertEqual(result["sent"], 0)
        self.assertEqual(result["unconfirmed"], 1)
        self.assertEqual(result["failed"], 0)
        mark_sent.assert_called_once()

    @patch.object(notification_worker, "mark_notification_failed", return_value="pending")
    @patch.object(
        notification_worker,
        "send_notification",
        side_effect=OSError("simulated SMTP failure"),
    )
    @patch.object(
        notification_worker,
        "claim_due_notifications",
        return_value=[{"id": 1, "lease_token": "lease-1"}],
    )
    def test_smtp_failure_is_recorded(
        self, claim, send, mark_failed
    ):
        result = notification_worker.run_notification_worker(
            Path("/unused/test.db"), limit=1
        )

        self.assertEqual(result["sent"], 0)
        self.assertEqual(result["failed"], 1)
        self.assertEqual(result["unconfirmed"], 0)
        mark_failed.assert_called_once()
        self.assertEqual(
            mark_failed.call_args.args[3],
            "smtp_oserror",
        )


if __name__ == "__main__":
    unittest.main()
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v
