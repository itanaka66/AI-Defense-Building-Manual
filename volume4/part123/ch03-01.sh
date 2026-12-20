# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 3: Recovery and Expiry
# Section: 3.1 resolve_execution_recovery()
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add outer transaction protection tests for resolve_execution_recovery
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_execution_gateway.py \
  /var/tmp/test_execution_gateway.py.before_recovery_transaction_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

needle = '''    def test_recovery_can_be_resolved_as_succeeded(self):
'''

addition = '''    def test_recovery_resolution_preserves_caller_transaction_on_success(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (
                'outer-time', 'outer-actor', 'outer-change',
                'test', 'outer-target', 'outer-reason'
            )
            """
        )

        result = self.resolve("succeeded")

        self.assertEqual(result["status"], "succeeded")
        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (self.execution_id,),
        ).fetchone()["status"]
        self.assertEqual(status, "recovery_required")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            0,
        )

    def test_recovery_resolution_failure_preserves_caller_transaction_and_rolls_back_own_changes(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (
                'outer-time', 'outer-actor', 'outer-change',
                'test', 'outer-target', 'outer-reason'
            )
            """
        )
        self.conn.execute(
            """
            CREATE TRIGGER reject_execution_recovery_audit
            BEFORE INSERT ON audit_logs
            WHEN NEW.action = 'execution_recovery_resolved_succeeded'
            BEGIN
                SELECT RAISE(ABORT, 'forced recovery audit failure');
            END
            """
        )

        with self.assertRaises(sqlite3.IntegrityError):
            self.resolve("succeeded")

        self.assertTrue(self.conn.in_transaction)
        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (self.execution_id,),
        ).fetchone()["status"]
        self.assertEqual(status, "recovery_required")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            1,
        )
        self.conn.rollback()

    def test_recovery_can_be_resolved_as_succeeded(self):
'''
if source.count(needle) != 1:
    raise SystemExit("RECOVERY_TEST_INSERTION_POINT_NOT_FOUND_OR_AMBIGUOUS")

path.write_text(source.replace(needle, addition, 1))
print("RECOVERY_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionRecovery.test_recovery_resolution_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionRecovery.test_recovery_resolution_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
