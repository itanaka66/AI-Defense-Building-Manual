# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 3: Adding Tests
# Section: 3.1 Migrating While Keeping Verification Records
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add an integration migration test for old execution_records that keeps verification history
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

marker = "\n\nclass TestExecutionStateMigration(unittest.TestCase):"

test = '''

    def test_database_initialization_migrates_execution_records_with_verification_history(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history, execution_verification

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "legacy-execution-with-verification.db"
            conn = sqlite3.connect(db_path)
            try:
                conn.execute("PRAGMA foreign_keys = ON")
                conn.execute("""
                    CREATE TABLE action_proposals (
                        proposal_id TEXT PRIMARY KEY
                    )
                """)
                conn.execute(
                    "INSERT INTO action_proposals (proposal_id) VALUES (?)",
                    ("proposal-1",),
                )
                conn.execute("""
                    CREATE TABLE execution_records (
                        execution_id TEXT PRIMARY KEY,
                        proposal_id TEXT NOT NULL UNIQUE,
                        executor_id TEXT NOT NULL,
                        action_type TEXT NOT NULL,
                        target_ip TEXT,
                        ttl_seconds INTEGER,
                        status TEXT NOT NULL CHECK (
                            status IN ('claimed', 'executing', 'succeeded', 'failed')
                        ),
                        claimed_at TEXT NOT NULL,
                        started_at TEXT,
                        completed_at TEXT,
                        FOREIGN KEY (proposal_id)
                            REFERENCES action_proposals(proposal_id)
                    )
                """)
                conn.execute("""
                    INSERT INTO execution_records (
                        execution_id, proposal_id, executor_id, action_type,
                        target_ip, ttl_seconds, status, claimed_at,
                        started_at, completed_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, (
                    "execution-1", "proposal-1", "executor-1", "notify",
                    None, None, "succeeded",
                    "2026-01-01T00:00:00+00:00",
                    "2026-01-01T00:00:01+00:00",
                    "2026-01-01T00:00:02+00:00",
                ))

                execution_verification.initialize_execution_verification_schema(conn)
                conn.execute("""
                    INSERT INTO execution_verifications (
                        verification_id, execution_id, verifier_id,
                        verifier_principal_id, result, evidence_type,
                        evidence_ref, reason, verified_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, (
                    "verification-1", "execution-1", "verifier-1",
                    "verifier-principal-1", "verified", "manual",
                    "synthetic-evidence", "migration test",
                    "2026-01-01T00:00:03+00:00",
                ))
                conn.commit()
            finally:
                conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                analysis_history.initialize_database()

                check_conn = analysis_history._connect()
                try:
                    self.assertEqual(
                        check_conn.execute("PRAGMA foreign_keys").fetchone()[0],
                        1,
                    )
                finally:
                    check_conn.close()

            conn = sqlite3.connect(db_path)
            try:
                self.assertEqual(
                    conn.execute(
                        "SELECT status, executor_principal_id "
                        "FROM execution_records WHERE execution_id = ?",
                        ("execution-1",),
                    ).fetchone(),
                    ("succeeded", None),
                )
                self.assertEqual(
                    conn.execute(
                        "SELECT verification_id, execution_id, verifier_principal_id "
                        "FROM execution_verifications"
                    ).fetchall(),
                    [("verification-1", "execution-1", "verifier-principal-1")],
                )
                self.assertEqual(
                    conn.execute("PRAGMA foreign_key_check").fetchall(),
                    [],
                )
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
            finally:
                conn.close()
'''

count = source.count(marker)
if count != 1:
    raise SystemExit(
        f"Safety stop: insertion point is not unique (count={count}). File not changed."
    )

path.write_text(source.replace(marker, test + marker, 1))
print("test_insertion: succeeded")
print("insertion_count:", count)
PY
