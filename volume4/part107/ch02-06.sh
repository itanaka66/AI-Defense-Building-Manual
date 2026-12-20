# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 2: The DB Wrappers
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: add integration tests of the DB wrappers with principals
# Changes: shadow test code only. Uses a temporary DB. Production DB and production services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
text = path.read_text()

marker = "\n\nclass TestExecutionStateMigration(unittest.TestCase):"
test = '''

    def test_database_wrappers_preserve_executor_principal(self):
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
            finish_execution_from_database,
        )

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "principal-gateway-test.db"
            proposal_id = str(uuid4())
            principal_id = "authenticated-executor-01"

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
                    "integration-test-executor",
                    executor_principal_id=principal_id,
                )
                self.assertEqual(claimed["status"], "claimed")

                started = start_execution_from_database(
                    claimed["execution_id"],
                    "integration-test-executor",
                    executor_principal_id=principal_id,
                )
                self.assertEqual(started["status"], "executing")

                finished = finish_execution_from_database(
                    claimed["execution_id"],
                    "integration-test-executor",
                    True,
                    executor_principal_id=principal_id,
                )
                self.assertEqual(finished["status"], "succeeded")

            conn = sqlite3.connect(db_path)
            try:
                row = conn.execute(
                    """SELECT status, executor_principal_id
                       FROM execution_records WHERE proposal_id = ?""",
                    (proposal_id,),
                ).fetchone()
                self.assertEqual(row, ("succeeded", principal_id))
            finally:
                conn.close()
'''

if text.count(marker) != 1:
    raise SystemExit("TEST_INSERT_MARKER_NOT_UNIQUE")

path.write_text(text.replace(marker, test + marker, 1))
print("PRINCIPAL_DATABASE_WRAPPER_TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  tests/test_execution_gateway.py
