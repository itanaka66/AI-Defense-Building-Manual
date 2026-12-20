# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 2: Initializing the Execution Table
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add transaction ownership tests for initialize_execution_schema
# Changes: yes (only the shadow's tests/test_execution_gateway.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

marker = "\nclass TestExecutionGatewayDatabaseIntegration(unittest.TestCase):\n"

if source.count(marker) != 1:
    raise SystemExit("TEST_CLASS_MARKER_NOT_UNIQUE: no changes made")

tests = '''

class TestExecutionSchemaTransactionOwnership(unittest.TestCase):
    def test_schema_initialization_preserves_caller_transaction(self):
        conn = sqlite3.connect(":memory:")
        try:
            conn.execute("BEGIN IMMEDIATE")
            initialize_execution_schema(conn)

            self.assertTrue(conn.in_transaction)

            conn.rollback()

            table = conn.execute(
                "SELECT name FROM sqlite_master "
                "WHERE type = 'table' AND name = 'execution_records'"
            ).fetchone()
            self.assertIsNone(table)
        finally:
            conn.close()

    def test_failed_schema_initialization_preserves_caller_transaction(self):
        from unittest.mock import patch
        from app.services import execution_gateway

        conn = sqlite3.connect(":memory:")
        try:
            conn.execute("BEGIN IMMEDIATE")

            invalid_schema = (
                "CREATE TABLE transaction_probe (id INTEGER PRIMARY KEY);"
                + chr(10)
                + "INVALID SQL STATEMENT;"
            )

            with patch.object(
                execution_gateway,
                "EXECUTION_SCHEMA",
                invalid_schema,
            ):
                with self.assertRaises(sqlite3.OperationalError):
                    initialize_execution_schema(conn)

            self.assertTrue(conn.in_transaction)

            conn.rollback()

            table = conn.execute(
                "SELECT name FROM sqlite_master "
                "WHERE type = 'table' AND name = 'transaction_probe'"
            ).fetchone()
            self.assertIsNone(table)
        finally:
            conn.close()

'''

path.write_text(source.replace(marker, tests + marker, 1))
print("EXECUTION_SCHEMA_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_gateway.TestExecutionSchemaTransactionOwnership \
  -v
