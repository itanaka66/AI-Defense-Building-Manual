# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add 2 transaction boundary tests for the verification function to reproduce the problem
# Changes: only the shadow's tests/test_execution_verification_service.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

needle = "    def test_schema_initialization_preserves_caller_transaction(self):\n"

addition = '''    def test_record_preserves_caller_transaction_on_success(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            "INSERT INTO audit_logs "
            "(occurred_at, actor, action, target_type, target_id, reason) "
            "VALUES (?, ?, ?, ?, ?, ?)",
            ("2026-01-01T00:00:00Z", "test", "pending", "test", "verify-txn", None),
        )

        result = self.record()

        self.assertTrue(self.conn.in_transaction)
        self.conn.commit()

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE target_id = ?",
                ("verify-txn",),
            ).fetchone()[0],
            1,
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications WHERE verification_id = ?",
                (result["verification_id"],),
            ).fetchone()[0],
            1,
        )

    def test_record_failure_preserves_caller_transaction(self):
        self.conn.execute("BEGIN IMMEDIATE")
        self.conn.execute(
            "INSERT INTO audit_logs "
            "(occurred_at, actor, action, target_type, target_id, reason) "
            "VALUES (?, ?, ?, ?, ?, ?)",
            ("2026-01-01T00:00:00Z", "test", "pending", "test", "verify-fail-txn", None),
        )

        with self.assertRaises(ExecutionIntegrityError):
            self.record(verifier_principal_id="executor-principal-1")

        self.assertTrue(self.conn.in_transaction)
        self.conn.rollback()

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE target_id = ?",
                ("verify-fail-txn",),
            ).fetchone()[0],
            0,
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

'''
if needle not in source:
    raise SystemExit("Insertion point not found; no changes made")
if "test_record_preserves_caller_transaction_on_success" in source:
    raise SystemExit("Tests already exist; no changes made")

path.write_text(source.replace(needle, addition + needle, 1))
print("VERIFICATION_TRANSACTION_TESTS_ADDED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service.TestExecutionVerificationService.test_record_preserves_caller_transaction_on_success \
  tests.test_execution_verification_service.TestExecutionVerificationService.test_record_failure_preserves_caller_transaction -v
