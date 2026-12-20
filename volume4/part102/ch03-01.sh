# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 3: Dedicated Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: shadow tests/test_execution_verification_service.py only
# Purpose: add a dedicated unittest for the verification service
# Changes: 1 shadow test file only. No production source or DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

cat > tests/test_execution_verification_service.py <<'PY'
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
        self.conn.executescript("""
            CREATE TABLE execution_records (
                execution_id TEXT PRIMARY KEY,
                executor_id TEXT NOT NULL,
                status TEXT NOT NULL
            );

            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT
            );
        """)
        initialize_execution_verification_schema(self.conn)

        self.execution_id = str(uuid4())
        self.conn.execute(
            """
            INSERT INTO execution_records (
                execution_id, executor_id, status
            ) VALUES (?, ?, ?)
            """,
            (self.execution_id, "executor-1", "succeeded"),
        )
        self.conn.commit()

    def tearDown(self):
        self.conn.close()

    def record(self, **overrides):
        values = {
            "conn": self.conn,
            "execution_id": self.execution_id,
            "verifier_id": "independent-verifier",
            "result": "verified",
            "evidence_type": "manual",
            "reason": "Independent verification test",
            "evidence_ref": "synthetic-evidence",
        }
        values.update(overrides)
        return record_execution_verification(**values)

    def test_independent_verification_is_persisted_and_audited(self):
        result = self.record()

        row = self.conn.execute(
            "SELECT * FROM execution_verifications"
        ).fetchone()
        audit = self.conn.execute(
            "SELECT * FROM audit_logs"
        ).fetchone()

        self.assertEqual(result["execution_id"], self.execution_id)
        self.assertEqual(row["verifier_id"], "independent-verifier")
        self.assertEqual(row["result"], "verified")
        self.assertEqual(audit["actor"], "independent-verifier")
        self.assertEqual(
            audit["action"], "execution_verification_verified"
        )
        self.assertEqual(
            audit["target_id"], result["verification_id"]
        )

    def test_executor_cannot_verify_own_execution(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(verifier_id="executor-1")

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0],
            0,
        )

    def test_executing_state_cannot_be_verified(self):
        self.conn.execute(
            "UPDATE execution_records SET status = 'executing' "
            "WHERE execution_id = ?",
            (self.execution_id,),
        )
        self.conn.commit()

        with self.assertRaises(ExecutionConflictError):
            self.record()

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_unknown_execution_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(execution_id=str(uuid4()))

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_evidence_is_required(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(evidence_ref=None, evidence_sha256=None)

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_invalid_sha256_is_rejected(self):
        with self.assertRaises(ExecutionIntegrityError):
            self.record(
                evidence_ref=None,
                evidence_sha256="not-a-sha256",
            )

        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_verifications"
            ).fetchone()[0],
            0,
        )

    def test_verification_records_are_immutable(self):
        result = self.record()
        verification_id = result["verification_id"]

        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                "UPDATE execution_verifications "
                "SET reason = 'tampered' WHERE verification_id = ?",
                (verification_id,),
            )

        with self.assertRaises(sqlite3.IntegrityError):
            self.conn.execute(
                "DELETE FROM execution_verifications "
                "WHERE verification_id = ?",
                (verification_id,),
            )

        self.assertEqual(
            self.conn.execute(
                "SELECT reason FROM execution_verifications "
                "WHERE verification_id = ?",
                (verification_id,),
            ).fetchone()["reason"],
            "Independent verification test",
        )


if __name__ == "__main__":
    unittest.main()
PY

echo "TEST_FILE_CREATED"
