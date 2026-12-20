# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 2: finish and Cancellation
# Section: 2.3 confirm_execution_cancel()
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add outer transaction protection tests for confirm_execution_cancel
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_execution_gateway.py \
  /var/tmp/test_execution_gateway.py.before_confirm_cancel_transaction_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

needle = '''    def test_claim_requires_both_records_approved(self):
'''

addition = '''    def test_confirm_cancel_preserves_caller_transaction_on_success(self):
        self.add_proposal()
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], "test-executor")
        request_execution_cancel(
            self.conn, claimed["execution_id"], "test-executor"
        )
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES ('outer-time', 'outer-actor', 'outer-change',
                      'test', 'outer-target')
            """
        )

        result = confirm_execution_cancel(
            self.conn, claimed["execution_id"], "test-executor"
        )

        self.assertEqual(result["status"], "cancelled")
        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (claimed["execution_id"],),
        ).fetchone()["status"]
        self.assertEqual(status, "cancel_requested")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            0,
        )

    def test_confirm_cancel_failure_preserves_caller_transaction_and_rolls_back_own_changes(self):
        self.add_proposal()
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], "test-executor")
        request_execution_cancel(
            self.conn, claimed["execution_id"], "test-executor"
        )
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES ('outer-time', 'outer-actor', 'outer-change',
                      'test', 'outer-target')
            """
        )
        self.conn.execute(
            """
            CREATE TRIGGER reject_execution_cancel_confirmed_audit
            BEFORE INSERT ON audit_logs
            WHEN NEW.action = 'execution_cancelled_confirmed'
            BEGIN
                SELECT RAISE(ABORT, 'forced audit failure');
            END
            """
        )

        with self.assertRaises(sqlite3.IntegrityError):
            confirm_execution_cancel(
                self.conn, claimed["execution_id"], "test-executor"
            )

        self.assertTrue(self.conn.in_transaction)
        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (claimed["execution_id"],),
        ).fetchone()["status"]
        self.assertEqual(status, "cancel_requested")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            1,
        )
        self.conn.rollback()

    def test_claim_requires_both_records_approved(self):
'''
if source.count(needle) != 1:
    raise SystemExit("TEST_INSERTION_POINT_NOT_FOUND_OR_AMBIGUOUS")

path.write_text(source.replace(needle, addition, 1))
print("CONFIRM_CANCEL_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway.test_confirm_cancel_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionGateway.test_confirm_cancel_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
