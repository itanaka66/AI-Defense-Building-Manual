# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 3: Initializing the Execution Verification Table
# Section: 3.2 Adding Tests
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify that the caller's transaction is kept when initialization fails
# Changes: yes (only the shadow's test file; the app itself and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

marker = "    def test_verification_records_are_immutable(self):\n"
test = '''    def test_failed_schema_initialization_preserves_caller_transaction(self):
        self.conn.execute(
            "CREATE TRIGGER trg_execution_verifications_no_update "
            "BEFORE UPDATE ON execution_records BEGIN SELECT 1; END"
        )
        self.conn.commit()

        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            "INSERT INTO audit_logs "
            "(occurred_at, actor, action, target_type, target_id, reason) "
            "VALUES (?, ?, ?, ?, ?, ?)",
            ("2026-01-01T00:00:00Z", "test", "pending", "test", "txn-fail", None),
        )

        with self.assertRaises(sqlite3.OperationalError):
            initialize_execution_verification_schema(self.conn)

        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

        row = self.conn.execute(
            "SELECT COUNT(*) FROM audit_logs WHERE target_id = ?",
            ("txn-fail",),
        ).fetchone()
        self.assertEqual(row[0], 0)

'''
if source.count(marker) != 1:
    raise SystemExit("Expected exactly one insertion point")

path.write_text(source.replace(marker, test + marker, 1))
print("FAILED_INITIALIZATION_TRANSACTION_TEST_ADDED")
PY

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_verification_service.TestExecutionVerificationService.test_failed_schema_initialization_preserves_caller_transaction -v
