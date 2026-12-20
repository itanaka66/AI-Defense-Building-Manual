# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 2: The DB Wrappers
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: add a test rejecting principal mismatch in the cancel confirmation DB wrapper
# Changes: 1 shadow test file only. Production source and DB are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

marker = "    def test_database_cancel_request_wrapper_rejects_different_principal(self):"
if source.count(marker) != 1:
    raise SystemExit("EXPECTED_UNIQUE_INSERTION_MARKER_NOT_FOUND")

test = '''    def test_database_cancel_confirmation_wrapper_rejects_different_principal(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from uuid import uuid4
        from app.services import analysis_history
        from app.services.execution_gateway import (
            initialize_execution_schema,
            claim_execution_from_database,
            start_execution_from_database,
            request_execution_cancel_from_database,
            confirm_execution_cancel_from_database,
            ExecutionIntegrityError,
        )

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "principal-cancel-confirm-reject-test.db"
            proposal_id = str(uuid4())
            owner = "principal-owner"

            conn = sqlite3.connect(db_path)
            conn.execute("PRAGMA foreign_keys = ON")
            conn.executescript("""
                CREATE TABLE action_proposals (
                    proposal_id TEXT PRIMARY KEY,
                    status TEXT NOT NULL,
                    action_type TEXT NOT NULL,
                    target_ip TEXT,
                    ttl_seconds INTEGER,
                    requires_human_approval INTEGER NOT NULL
                );
                CREATE TABLE action_approvals (
                    proposal_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL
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
            initialize_execution_schema(conn)
            conn.execute(
                """INSERT INTO action_proposals
                   VALUES (?, 'approved', 'notify', NULL, NULL, 1)""",
                (proposal_id,),
            )
            conn.execute(
                "INSERT INTO action_approvals VALUES (?, 'approved')",
                (proposal_id,),
            )
            conn.commit()
            conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                claimed = claim_execution_from_database(
                    proposal_id,
                    "shared-executor-label",
                    executor_principal_id=owner,
                )
                start_execution_from_database(
                    claimed["execution_id"],
                    "shared-executor-label",
                    executor_principal_id=owner,
                )
                requested = request_execution_cancel_from_database(
                    claimed["execution_id"],
                    "shared-executor-label",
                    executor_principal_id=owner,
                )
                self.assertEqual(requested["status"], "cancel_requested")

                with self.assertRaises(ExecutionIntegrityError):
                    confirm_execution_cancel_from_database(
                        claimed["execution_id"],
                        "shared-executor-label",
                        executor_principal_id="principal-attacker",
                    )

            conn = sqlite3.connect(db_path)
            try:
                status = conn.execute(
                    "SELECT status FROM execution_records WHERE execution_id = ?",
                    (claimed["execution_id"],),
                ).fetchone()[0]
                self.assertEqual(status, "cancel_requested")
            finally:
                conn.close()


'''
path.write_text(source.replace(marker, test + marker, 1))
print("DATABASE_CANCEL_CONFIRMATION_PRINCIPAL_REJECTION_TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_execution_gateway.py
