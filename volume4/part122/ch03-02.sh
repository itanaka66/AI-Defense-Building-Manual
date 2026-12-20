# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 3: Dependency History and the Notification Outbox
# Section: 3.1 dependency_history
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add and run initialization and rollback tests for dependency_history
# Changes: yes (only the shadow's tests/test_dependency_history.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > tests/test_dependency_history.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.services import dependency_history


class TestDependencyHistoryInitialization(unittest.TestCase):
    def test_initialization_creates_schema_and_is_idempotent(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "dependency.db"

            dependency_history.initialize_dependency_history(db_path)
            dependency_history.initialize_dependency_history(db_path)

            conn = sqlite3.connect(str(db_path))
            try:
                tables = {
                    row[0]
                    for row in conn.execute(
                        "SELECT name FROM sqlite_master WHERE type = 'table'"
                    )
                }
                indexes = {
                    row[0]
                    for row in conn.execute(
                        "SELECT name FROM sqlite_master WHERE type = 'index'"
                    )
                }

                self.assertIn("dependency_monitor_history", tables)
                self.assertIn("dependency_monitor_state", tables)
                self.assertIn("idx_dependency_history_checked_at", indexes)
                self.assertIn("idx_dependency_history_name_time", indexes)
            finally:
                conn.close()

    def test_failed_initialization_rolls_back_partial_schema(self):
        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "dependency.db"
            invalid_schema = (
                "CREATE TABLE transaction_probe (id INTEGER PRIMARY KEY);"
                + chr(10)
                + "INVALID SQL STATEMENT;"
            )

            with patch.object(
                dependency_history,
                "SCHEMA",
                invalid_schema,
            ):
                with self.assertRaises(sqlite3.OperationalError):
                    dependency_history.initialize_dependency_history(db_path)

            conn = sqlite3.connect(str(db_path))
            try:
                probe = conn.execute(
                    "SELECT name FROM sqlite_master "
                    "WHERE type = 'table' AND name = 'transaction_probe'"
                ).fetchone()
                self.assertIsNone(probe)
            finally:
                conn.close()


if __name__ == "__main__":
    unittest.main()
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_dependency_history -v
