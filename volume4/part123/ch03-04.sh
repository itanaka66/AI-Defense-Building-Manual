# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 3: Recovery and Expiry
# Section: 3.2 expire_stale_executions()
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add outer transaction protection tests for expire_stale_executions
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_execution_gateway.py \
  /var/tmp/test_execution_gateway.py.before_timeout_transaction_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

needle = '''    def test_recovery_required_is_not_automatically_resolved(self):
'''

addition = '''    def test_timeout_preserves_caller_transaction_on_success(self):
        old = (self.now - self.timedelta(seconds=301)).isoformat()
        execution_id = self.add_execution("claimed", old)

        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES (
                'outer-time', 'outer-actor', 'outer-change',
                'test', 'outer-target'
            )
            """
        )

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )

        self.assertEqual(result["timed_out"], [execution_id])
        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (execution_id,),
        ).fetchone()["status"]
        self.assertEqual(status, "claimed")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            0,
        )

    def test_timeout_failure_preserves_caller_transaction_and_rolls_back_own_changes(self):
        old = (self.now - self.timedelta(seconds=301)).isoformat()
        execution_id = self.add_execution("claimed", old)

        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES (
                'outer-time', 'outer-actor', 'outer-change',
                'test', 'outer-target'
            )
            """
        )
        self.conn.execute(
            """
            CREATE TRIGGER reject_timeout_audit
            BEFORE INSERT ON audit_logs
            WHEN NEW.action = 'execution_timed_out'
            BEGIN
                SELECT RAISE(ABORT, 'forced timeout audit failure');
            END
            """
        )

        with self.assertRaises(sqlite3.IntegrityError):
            expire_stale_executions(
                self.conn, 300, 600, self.now
            )

        self.assertTrue(self.conn.in_transaction)
        status = self.conn.execute(
            "SELECT status FROM execution_records WHERE execution_id = ?",
            (execution_id,),
        ).fetchone()["status"]
        self.assertEqual(status, "claimed")
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            1,
        )
        self.conn.rollback()

    def test_recovery_required_is_not_automatically_resolved(self):
'''
if source.count(needle) != 1:
    raise SystemExit("TIMEOUT_TEST_INSERTION_POINT_NOT_FOUND_OR_AMBIGUOUS")

path.write_text(source.replace(needle, addition, 1))
print("TIMEOUT_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionTimeoutRecovery.test_timeout_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionTimeoutRecovery.test_timeout_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
