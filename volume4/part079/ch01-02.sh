# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 1: Adding Production DB Connections to the Gateway
# Section: 1.2 Adding Connection Functions and Initialization
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

# 1. Register execution schema in normal database initialization.
history_path = Path("app/services/analysis_history.py")
history = history_path.read_text()

old = '''def initialize_database() -> None:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    with _connection() as conn:
        conn.execute("PRAGMA journal_mode = WAL")
        conn.executescript(SCHEMA)

        audit_columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
        }
        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
'''

new = '''def initialize_database() -> None:
    from app.services.execution_gateway import EXECUTION_SCHEMA

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    with _connection() as conn:
        conn.execute("PRAGMA journal_mode = WAL")
        conn.executescript(SCHEMA)

        audit_columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
        }
        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

        conn.executescript(EXECUTION_SCHEMA)
'''

if old not in history:
    raise SystemExit("ABORT: initialize_database source did not match")
history_path.write_text(history.replace(old, new, 1))

# 2. Add production-DB wrappers using the existing connection manager.
gateway_path = Path("app/services/execution_gateway.py")
gateway = gateway_path.read_text()

if "def claim_execution_from_database(" in gateway:
    raise SystemExit("ABORT: database wrappers already exist")

gateway += '''

def claim_execution_from_database(proposal_id: str, executor_id: str) -> dict:
    """Claim an approved proposal using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return claim_execution(conn, proposal_id, executor_id)


def start_execution_from_database(execution_id: str, executor_id: str) -> dict:
    """Start a claimed execution using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return start_execution(conn, execution_id, executor_id)


def finish_execution_from_database(
    execution_id: str,
    executor_id: str,
    succeeded: bool,
) -> dict:
    """Record an executor-reported outcome using the configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return finish_execution(conn, execution_id, executor_id, succeeded)
'''
gateway_path.write_text(gateway)

# 3. Add isolated temporary-database integration tests.
test_path = Path("tests/test_execution_gateway.py")
tests = test_path.read_text()

if "class TestExecutionGatewayDatabaseIntegration" in tests:
    raise SystemExit("ABORT: integration tests already exist")

tests += '''

class TestExecutionGatewayDatabaseIntegration(unittest.TestCase):
    def test_database_initialization_creates_execution_schema_idempotently(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "initialization-test.db"
            with patch.object(analysis_history, "DB_PATH", db_path):
                analysis_history.initialize_database()
                analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            try:
                columns = conn.execute(
                    'PRAGMA table_info("execution_records")'
                ).fetchall()
                self.assertEqual(
                    [row[1] for row in columns],
                    [
                        "execution_id", "proposal_id", "executor_id",
                        "action_type", "target_ip", "ttl_seconds",
                        "status", "claimed_at", "started_at", "completed_at",
                    ],
                )
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
            finally:
                conn.close()

    def test_database_wrappers_use_isolated_configured_database(self):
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
            db_path = Path(directory) / "gateway-test.db"
            proposal_id = str(uuid4())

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
                    proposal_id, "integration-test-executor"
                )
                self.assertEqual(claimed["status"], "claimed")

                started = start_execution_from_database(
                    claimed["execution_id"], "integration-test-executor"
                )
                self.assertEqual(started["status"], "executing")

                finished = finish_execution_from_database(
                    claimed["execution_id"],
                    "integration-test-executor",
                    True,
                )
                self.assertEqual(finished["status"], "succeeded")

            conn = sqlite3.connect(db_path)
            try:
                status = conn.execute(
                    "SELECT status FROM execution_records WHERE proposal_id = ?",
                    (proposal_id,),
                ).fetchone()[0]
                audit_count = conn.execute(
                    "SELECT COUNT(*) FROM audit_logs"
                ).fetchone()[0]
                self.assertEqual(status, "succeeded")
                self.assertEqual(audit_count, 3)
            finally:
                conn.close()
'''

test_path.write_text(tests)

print("SOURCE_CHANGES=APPLIED")
print("FILES=3")
PY

PATCH_EXIT=$?
if [ "$PATCH_EXIT" -ne 0 ]; then
  echo "PATCH=FAILED"
  exit "$PATCH_EXIT"
fi

echo
echo "===== 1. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 2. TARGETED TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v || exit 1

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v || exit 1

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
