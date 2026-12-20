# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.3 A Test for Failure Partway
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a test that all DDL is rolled back when initialize_database fails partway
# Changes: yes (only the shadow's tests/test_execution_gateway.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

marker = "    def test_database_wrappers_use_isolated_configured_database(self):\n"

if source.count(marker) != 1:
    raise SystemExit("TEST_INSERTION_MARKER_NOT_UNIQUE: no changes made")

test = '''    def test_database_initialization_rolls_back_all_schema_changes_on_failure(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history, execution_gateway

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "initialization-rollback-test.db"

            with (
                patch.object(analysis_history, "DB_PATH", db_path),
                patch.object(
                    execution_gateway,
                    "migrate_execution_schema",
                    side_effect=RuntimeError("injected migration failure"),
                ),
            ):
                with self.assertRaisesRegex(
                    RuntimeError, "injected migration failure"
                ):
                    analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            try:
                tables = {
                    row[0]
                    for row in conn.execute(
                        "SELECT name FROM sqlite_master WHERE type = 'table'"
                    ).fetchall()
                }
                self.assertNotIn("analysis_runs", tables)
                self.assertNotIn("audit_logs", tables)
                self.assertNotIn("execution_records", tables)
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
            finally:
                conn.close()

'''

path.write_text(source.replace(marker, test + marker, 1))
print("INITIALIZATION_ROLLBACK_TEST_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration.test_database_initialization_rolls_back_all_schema_changes_on_failure \
  -v
