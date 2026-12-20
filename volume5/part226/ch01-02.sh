# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 226 — Chapter 1: Creating the Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

cat > /opt/ai-defense-manager/tests/test_execution_verification_service.py <<'PY'
import sqlite3
import unittest
from uuid import uuid4

from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
)
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)
from app.services.execution_verification_service import (
    record_execution_verification,
)


class TestExecutionVerificationService(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute("""
            CREATE TABLE execution_records (
                execution_id TEXT PRIMARY KEY,
                executor_principal_id TEXT,
                status TEXT NOT NULL
            )
        """)
        self.conn.execute("""
            CREATE TABLE audit_logs (
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT NOT NULL,
                actor_principal_id TEXT
            )
        """)
        initialize_execution_verification_schema(self.conn)
        self.execution_id = str(uuid4())
        self.conn.execute(
            """
            INSERT INTO execution_records (
                execution_id, executor_principal_id, status
            ) VALUES (?, ?, ?)
            """,
            (self.execution_id, "executor-principal", "succeeded"),
        )
        self.conn.commit()

    def tearDown(self):
        self.conn.close()

    def record(self, **overrides):
        values = {
            "conn": self.conn,
            "execution_id": self.execution_id,
            "verifier_id": "verifier-token",
            "verifier_principal_id": "independent-verifier",
            "result": "verified",
            "evidence_type": "firewall_state",
            "reason": "Independent firewall state verification",
            "evidence_ref": "inspect-evidence:" + str(uuid4()),
        }
        values.update(overrides)
        return record_execution_verification(**values)

    def counts(self):
        verifications = self.conn.execute(
            "SELECT COUNT(*) FROM execution_verifications"
        ).fetchone()[0]
        audits = self.conn.execute(
            "SELECT COUNT(*) FROM audit_logs"
        ).fetchone()[0]
        return verifications, audits

    def test_success_records_verification_and_audit(self):
        result = self.record()

        self.assertEqual(result["execution_id"], self.execution_id)
        self.assertEqual(result["result"], "verified")
        self.assertEqual(self.counts(), (1, 1))

        row = self.conn.execute(
            """
            SELECT verifier_id, verifier_principal_id, evidence_type
            FROM execution_verifications
            WHERE verification_id = ?
            """,
            (result["verification_id"],),
        ).fetchone()
        self.assertEqual(
            tuple(row),
            ("verifier-token", "independent-verifier", "firewall_state"),
        )

        audit = self.conn.execute(
            """
            SELECT actor, action, target_type, target_id, actor_principal_id
            FROM audit_logs
            """
        ).fetchone()
        self.assertEqual(audit["actor"], "verifier-token")
        self.assertEqual(audit["action"], "execution_verification_verified")
        self.assertEqual(audit["target_type"], "execution_verification")
        self.assertEqual(audit["target_id"], result["verification_id"])
        self.assertEqual(
            audit["actor_principal_id"], "independent-verifier"
        )

    def test_same_executor_principal_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(verifier_principal_id="executor-principal")
        self.assertEqual(self.counts(), (0, 0))

    def test_missing_executor_principal_is_rejected(self):
        self.conn.execute(
            "UPDATE execution_records SET executor_principal_id = NULL "
            "WHERE execution_id = ?",
            (self.execution_id,),
        )
        self.conn.commit()

        with self.assertRaises(ExecutionIntegrityError):
            self.record()
        self.assertEqual(self.counts(), (0, 0))

    def test_nonterminal_execution_is_rejected(self):
        self.conn.execute(
            "UPDATE execution_records SET status = 'executing' "
            "WHERE execution_id = ?",
            (self.execution_id,),
        )
        self.conn.commit()

        with self.assertRaises(ExecutionConflictError):
            self.record()
        self.assertEqual(self.counts(), (0, 0))

    def test_missing_execution_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(execution_id=str(uuid4()))
        self.assertEqual(self.counts(), (0, 0))

    def test_invalid_result_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(result="unknown")
        self.assertEqual(self.counts(), (0, 0))

    def test_invalid_evidence_type_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(evidence_type="unknown")
        self.assertEqual(self.counts(), (0, 0))

    def test_evidence_reference_or_hash_is_required(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(evidence_ref=None, evidence_sha256=None)
        self.assertEqual(self.counts(), (0, 0))

    def test_invalid_sha256_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(
                evidence_ref=None,
                evidence_sha256="not-a-sha256",
            )
        self.assertEqual(self.counts(), (0, 0))

    def test_sha256_only_evidence_is_accepted(self):
        result = self.record(
            evidence_ref=None,
            evidence_sha256="a" * 64,
        )
        self.assertEqual(result["result"], "verified")
        self.assertEqual(self.counts(), (1, 1))

    def test_audit_failure_rolls_back_verification(self):
        self.conn.execute("""
            CREATE TRIGGER reject_test_audit
            BEFORE INSERT ON audit_logs
            BEGIN
                SELECT RAISE(ABORT, 'synthetic audit failure');
            END
        """)
        self.conn.commit()

        with self.assertRaises(sqlite3.IntegrityError):
            self.record()

        self.assertEqual(self.counts(), (0, 0))


if __name__ == "__main__":
    unittest.main()
PY
