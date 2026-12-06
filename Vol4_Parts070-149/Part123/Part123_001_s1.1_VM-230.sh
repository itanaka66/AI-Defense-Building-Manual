# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add outer transaction protection tests for claim_execution
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_execution_gateway.py \
  /var/tmp/test_execution_gateway.py.before_claim_transaction_tests

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

needle = '''    def test_duplicate_claim_is_rejected(self):
        self.add_proposal()
        self.claim()
'''

addition = '''    def test_claim_preserves_caller_transaction_on_success(self):
        self.add_proposal()
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES ('outer-time', 'outer-actor', 'outer-change',
                      'test', 'outer-target')
            """
        )

        result = self.claim()

        self.assertTrue(self.conn.in_transaction)
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_records WHERE execution_id = ?",
                (result["execution_id"],),
            ).fetchone()[0],
            1,
        )
        self.conn.rollback()

        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            0,
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            0,
        )

    def test_claim_failure_preserves_caller_transaction_and_rolls_back_own_changes(self):
        self.add_proposal()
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
            CREATE TRIGGER reject_execution_claim_audit
            BEFORE INSERT ON audit_logs
            WHEN NEW.action = 'execution_claimed'
            BEGIN
                SELECT RAISE(ABORT, 'forced audit failure');
            END
            """
        )

        with self.assertRaises(ExecutionConflictError):
            self.claim()

        self.assertTrue(self.conn.in_transaction)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            0,
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE action = 'outer-change'"
            ).fetchone()[0],
            1,
        )
        self.conn.rollback()

    def test_duplicate_claim_is_rejected(self):
        self.add_proposal()
        self.claim()
'''

if needle not in source:
    raise SystemExit("TEST_INSERTION_POINT_NOT_FOUND")

path.write_text(source.replace(needle, addition, 1))
print("CLAIM_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway.test_claim_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionGateway.test_claim_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
