# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 3: Initializing the Execution Verification Table
# Section: 3.2 Adding Tests
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests as the ai-defense service user)
# Purpose: fix and run the test keeping the caller's transaction on initialization failure
# Changes: yes (only the shadow's test file; the app itself and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

start = source.index(
    "    def test_failed_schema_initialization_preserves_caller_transaction(self):\n"
)
end = source.index(
    "    def test_verification_records_are_immutable(self):\n",
    start,
)

replacement = '''    def test_failed_schema_initialization_preserves_caller_transaction(self):
        from unittest.mock import patch

        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            "INSERT INTO audit_logs "
            "(occurred_at, actor, action, target_type, target_id, reason) "
            "VALUES (?, ?, ?, ?, ?, ?)",
            ("2026-01-01T00:00:00Z", "test", "pending", "test", "txn-fail", None),
        )

        invalid_schema = (
            "CREATE TABLE transaction_probe (id INTEGER PRIMARY KEY);"
            "INVALID SQL STATEMENT;"
        )
        with patch(
            "app.services.execution_verification.VERIFICATION_SCHEMA",
            invalid_schema,
        ):
            with self.assertRaises(sqlite3.OperationalError):
                initialize_execution_verification_schema(self.conn)

        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

        row = self.conn.execute(
            "SELECT COUNT(*) FROM audit_logs WHERE target_id = ?",
            ("txn-fail",),
        ).fetchone()
        self.assertEqual(row[0], 0)

        probe = self.conn.execute(
            "SELECT COUNT(*) FROM sqlite_master "
            "WHERE type = 'table' AND name = 'transaction_probe'"
        ).fetchone()
        self.assertEqual(probe[0], 0)

'''
path.write_text(source[:start] + replacement + source[end:])
print("FAILED_INITIALIZATION_TEST_REPLACED")
PY

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_verification_service.TestExecutionVerificationService.test_failed_schema_initialization_preserves_caller_transaction -v
