# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 125 — Chapter 1: Tests for the Worker and the CLI
# Section: 1.2 The CLI's Exit Codes
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the exit codes and exception propagation of the notification worker CLI
# Changes: a new test file in the shadow; production unchanged

cd /var/tmp/ai-defense-manager-shadow || exit 1

if [ -e tests/test_notification_worker_cli.py ]; then
  echo "STOP: test_notification_worker_cli.py already exists"
  exit 1
fi

cat > tests/test_notification_worker_cli.py <<'PY'
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.cli import notification_worker as cli


class TestNotificationWorkerCLI(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = Path(self.temp_dir.name) / "test.db"
        self.db_path.touch()
        self.argv_patch = patch.object(
            sys, "argv", ["notification-worker", "--db-path", str(self.db_path)]
        )
        self.argv_patch.start()

    def tearDown(self):
        self.argv_patch.stop()
        self.temp_dir.cleanup()

    @patch.object(cli, "run_notification_worker", return_value={"status": "ok"})
    def test_ok_status_returns_zero(self, worker):
        self.assertEqual(cli.main(), 0)
        worker.assert_called_once_with(self.db_path, 10)

    @patch.object(cli, "run_notification_worker", return_value={"status": "disabled"})
    def test_disabled_status_returns_zero(self, worker):
        self.assertEqual(cli.main(), 0)

    @patch.object(
        cli, "run_notification_worker", return_value={"status": "config_error"}
    )
    def test_config_error_returns_two(self, worker):
        self.assertEqual(cli.main(), 2)

    @patch.object(
        cli,
        "run_notification_worker",
        side_effect=OSError("simulated database failure"),
    )
    def test_worker_exception_propagates(self, worker):
        with self.assertRaisesRegex(OSError, "simulated database failure"):
            cli.main()


if __name__ == "__main__":
    unittest.main()
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker_cli -v
