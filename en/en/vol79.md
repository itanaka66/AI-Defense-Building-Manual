---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 79: Connecting the Execution Gateway to the Production DB and Hardening It"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 79 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 78 we built the execution gateway and the `execution_records` table in the production DB. Here we do the following.

1. Check the connection functions for using the execution gateway with the production DB, and its inclusion in DB initialization
2. Make it re-check the approval state and the approved content (action type, IP, TTL) when execution starts
3. Identify what is missing from the execution flow (cancellation, timeout, recovery), and build a DB migration that adds execution states

The tests use only a temporary SQLite; there is no migration of the production DB, no defensive action and no service restart.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

> **Caution:** Run the check commands after moving to `/opt/ai-defense-manager`. In the original build, the working directory was left at `/root` once and every file search failed. Also, pasting a long command all at once sometimes mixed up the output.

# Chapter 1: Adding Production DB Connections to the Gateway

## 1.1 The Current Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY SOURCE ====="
sed -n '1,320p' app/services/execution_gateway.py

echo
echo "===== 2. DATABASE CONNECTION IMPLEMENTATION ====="
sed -n '75,130p' app/services/analysis_history.py

echo
echo "===== 3. APPROVAL TRANSACTION IMPLEMENTATION ====="
sed -n '1,260p' app/services/action_approval.py

echo
echo "===== 4. EXECUTION GATEWAY TEST COVERAGE ====="
grep -n -E \
  'def test_|BEGIN|commit|rollback|foreign_keys|audit_logs|claim_execution|start_execution|finish_execution' \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

The existing `_connect()` sets `sqlite3.Row`, foreign key constraints and a 5-second wait (busy timeout). The gateway's transaction design can be used as the foundation for connecting to the production DB.

## 1.2 Adding Connection Functions and Initialization

Three files change: `app/services/execution_gateway.py` (three connection functions for the production DB), `app/services/analysis_history.py` (create `execution_records` in `initialize_database()`) and `tests/test_execution_gateway.py`.

> **Run on: VM 230**

```bash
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
```

> **Caution:** In the original build, checking afterwards showed that the changes had already been applied to the three files. This script first checks that it matches the original source, so if it is rerun on the already-applied state, it stops without writing anything.

## 1.3 Checking That It Was Applied

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== INITIALIZE_DATABASE ====="
sed -n '108,130p' app/services/analysis_history.py

echo "===== EXECUTION GATEWAY END ====="
tail -45 app/services/execution_gateway.py

echo "===== TEST FILE END ====="
tail -20 tests/test_execution_gateway.py

echo "===== SERVICE ====="
systemctl is-active ai-defense-manager.service
```

We confirmed that `initialize_database()` includes the processing that creates `EXECUTION_SCHEMA`, and that `execution_gateway.py` has the three functions for the production DB.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 2. EXECUTION GATEWAY TESTS ====="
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
```

| Item | Result |
|---|---|
| Python compile | passed |
| Execution gateway tests | 17 passed |
| All tests | **133 passed** |
| Re-running initialization of a temporary DB (same result every time) | passed |

# Chapter 2: Re-checking When Execution Starts

## 2.1 Safety Audit

Before adding real defensive actions, we check prevention of rewriting after approval, revocation of approval, interruption and recovery of execution, and test coverage.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY ====="
sed -n '1,360p' app/services/execution_gateway.py

echo
echo "===== 2. APPROVAL SERVICE ====="
sed -n '1,280p' app/services/action_approval.py

echo
echo "===== 3. EXECUTION DATABASE SCHEMA ====="
grep -n -A30 -B5 -E \
  'CREATE TABLE IF NOT EXISTS (action_proposals|action_approvals|execution_records)|CREATE TABLE IF NOT EXISTS audit_logs' \
  app/services/analysis_history.py

echo
echo "===== 4. EXECUTION TESTS ====="
sed -n '1,360p' tests/test_execution_gateway.py

echo
echo "===== 5. RELATED STATE / CANCELLATION SEARCH ====="
grep -R -n -E \
  'cancel_execution|revoke_approval|execution.*timeout|expires_at|expires.*ttl|execution_records|status.*executing' \
  app tests --include='*.py' \
  --exclude-dir='__pycache__' | head -160

echo
echo "===== 6. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: COMPLETE SOURCE ====="
nl -ba app/services/execution_gateway.py | sed -n '1,340p'

echo
echo "===== APPROVAL API: COMPLETE SOURCE ====="
nl -ba app/api/approvals.py | sed -n '1,260p'

echo
echo "===== ACTION PROPOSAL CREATION AND PERSISTENCE ====="
grep -R -n -A35 -B15 -E \
  'action_proposals|action_approvals|ActionProposal\(' \
  app --include='*.py' --exclude-dir='__pycache__' | head -300
```

| Problem | Details |
|---|---|
| Approval is not re-checked when execution starts | `start_execution()` looks only at `execution_records`; even if the proposal or approval state changes, it may proceed to `executing` |
| The approved content is not compared with the execution content | `claim_execution()` copies the IP, TTL and action type into the execution record, but `start_execution()` does not check that they match the original proposal |
| No revocation of approval | there is only approve and reject; an approved proposal cannot be withdrawn |

## 2.2 Adding the Re-checks

The DB schema is not changed; only `app/services/execution_gateway.py` and `tests/test_execution_gateway.py` change.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

python3 - <<'PY'
from pathlib import Path

source_path = Path("app/services/execution_gateway.py")
source = source_path.read_text()

old = '''        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")
'''

new = '''        row = conn.execute(
            """
            SELECT
                e.executor_id, e.status, e.proposal_id,
                e.action_type, e.target_ip, e.ttl_seconds,
                p.status AS proposal_status,
                p.action_type AS proposal_action_type,
                p.target_ip AS proposal_target_ip,
                p.ttl_seconds AS proposal_ttl_seconds,
                p.requires_human_approval,
                a.decision
            FROM execution_records AS e
            JOIN action_proposals AS p ON p.proposal_id = e.proposal_id
            JOIN action_approvals AS a ON a.proposal_id = p.proposal_id
            WHERE e.execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError(
                "Execution, proposal, or approval record not found"
            )
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")
        if row["proposal_status"] != "approved" or row["decision"] != "approved":
            raise ProposalNotApprovedError(
                "Proposal and approval must remain approved until execution starts"
            )
        if row["requires_human_approval"] != 1:
            raise ExecutionIntegrityError("Human approval is no longer enforced")
        if (
            row["action_type"] != row["proposal_action_type"]
            or row["target_ip"] != row["proposal_target_ip"]
            or row["ttl_seconds"] != row["proposal_ttl_seconds"]
        ):
            raise ExecutionIntegrityError(
                "Approved proposal details differ from the claimed execution"
            )

        _validate_action(row)
'''

if source.count(old) != 1:
    raise SystemExit("ABORT: start_execution block did not match exactly once")

test_path = Path("tests/test_execution_gateway.py")
tests = test_path.read_text()
marker = "    def test_cannot_finish_before_start(self):\n"

new_tests = '''    def test_start_rejects_proposal_that_is_no_longer_approved(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET status = 'rejected' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ProposalNotApprovedError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_approval_that_is_no_longer_approved(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_approvals SET decision = 'rejected' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ProposalNotApprovedError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_target_ip(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET target_ip = '1.1.1.1' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_ttl(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET ttl_seconds = 600 WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_action_type(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET action_type = 'notify' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

'''

if tests.count(marker) != 1:
    raise SystemExit("ABORT: test insertion point did not match exactly once")

source_path.write_text(source.replace(old, new, 1))
test_path.write_text(tests.replace(marker, new_tests + marker, 1))
print("SOURCE_CHANGE=APPLIED")
print("TEST_CHANGE=APPLIED")
PY

RESULT=$?
[ "$RESULT" -eq 0 ] || exit "$RESULT"

echo
echo "===== COMPILE CHECK ====="
venv/bin/python -m py_compile app/services/execution_gateway.py tests/test_execution_gateway.py
[ "$?" -eq 0 ] || exit 1

echo
echo "===== TARGETED TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_execution_gateway -v
[ "$?" -eq 0 ] || exit 1

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
```

| Item | Result |
|---|---|
| Execution gateway tests | 22 passed |
| All tests | **138 passed** |

When execution starts, it now re-checks the following.

1. Both the proposal and the approval are still `approved`
2. Human approval is still required
3. The action type, target IP and TTL match the execution record made at reservation time
4. If a check fails, the execution state is left as `claimed`

# Chapter 3: Adding Execution States

## 3.1 What Is Missing

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY ====="
grep -nE '^def |^class |status|claimed|executing|succeeded|failed|ttl|timeout|cancel|expire|recover|rollback' \
  app/services/execution_gateway.py

echo
echo "===== 2. APPROVAL SERVICE ====="
grep -nE '^def |^class |approved|rejected|pending|cancel|revoke|rollback' \
  app/services/action_approval.py

echo
echo "===== 3. API ROUTES ====="
grep -RInE 'approve|reject|cancel|revoke|execution|timeout|expire|recover' \
  app/api app/main.py --include='*.py'

echo
echo "===== 4. EXECUTION TEST COVERAGE ====="
grep -nE '^    def test_|cancel|revoke|timeout|expire|recover|finish|start|claim' \
  tests/test_execution_gateway.py

echo
echo "===== 5. RELATED EXECUTION / TTL IMPLEMENTATIONS ====="
grep -RInE 'execution_records|finish_execution|start_execution|claim_execution|ttl_seconds|expires_at|unblock|firewall' \
  app tests --include='*.py' | head -240

echo
echo "===== 6. SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

| Issue | Now | Needed |
|---|---|---|
| Cancelling execution | none | withdrawing `claimed` and `executing` |
| Revoking approval | none | linking the approval state and the execution state |
| Timeouts | none | detecting execution deadlines and abnormal ends |
| Recovery | none | recovering records left in `executing` |
| Automatic release when the TTL ends | none | a scheduler that lifts blocks, and failure handling |
| Verifying execution results | only records what the caller reports | compare with the result of the external execution |

In particular, `finish_execution()` does not check whether the actual firewall operation succeeded. If the caller reports success, it becomes `succeeded`. We first widen the execution state model.

## 3.2 The DB Constraint

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== 2. DATABASE INITIALIZATION ====="
grep -nE '^def initialize_database|^def |CREATE TABLE|ALTER TABLE|PRAGMA|EXECUTION_SCHEMA|executescript' \
  app/services/analysis_history.py

echo
echo "===== 3. DATABASE MIGRATION IMPLEMENTATION ====="
sed -n '1,150p' app/services/analysis_history.py

echo
echo "===== 4. EXECUTION GATEWAY TRANSACTION HANDLING ====="
sed -n '120,380p' app/services/execution_gateway.py

echo
echo "===== 5. EXECUTION SCHEMA TESTS ====="
sed -n '270,430p' tests/test_execution_gateway.py

echo
echo "===== 6. DATABASE BACKUP DIRECTORY METADATA ====="
stat -c '%A %U:%G %n' /root/ai-defense-manager-backups 2>/dev/null || true
```

`execution_records.status` had an SQLite `CHECK` constraint.

```sql
CHECK (
    status IN ('claimed', 'executing', 'succeeded', 'failed')
)
```

Adding `cancelled` and the like only in the Python code would have the DB reject the update. SQLite's `ALTER TABLE` cannot change the constraint, so we migrate by rebuilding the table.

## 3.3 Building the Migration and Testing It on a Temporary DB

We newly allow `cancel_requested` (a request to stop), `cancelled` (withdrawn), `timed_out` (timed out) and `recovery_required` (recovery needed). The existing four states and all records are kept. Three files change: `execution_gateway.py` (state definitions, the table-rebuild migration, prevention of double migration), `analysis_history.py` (call the migration during initialization) and `tests/test_execution_gateway.py`.

> **Run on: VM 230**

```bash
sudo -i
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY EXECUTION STATE MIGRATION ====="
python3 - <<'PY'
from pathlib import Path

gateway = Path("app/services/execution_gateway.py")
history = Path("app/services/analysis_history.py")
tests = Path("tests/test_execution_gateway.py")

s = gateway.read_text()

old_status = """    status TEXT NOT NULL CHECK (
        status IN ('claimed', 'executing', 'succeeded', 'failed')
    ),"""
new_status = """    status TEXT NOT NULL CHECK (
        status IN (
            'claimed', 'executing', 'cancel_requested', 'cancelled',
            'timed_out', 'recovery_required', 'succeeded', 'failed'
        )
    ),"""

if old_status not in s:
    raise SystemExit("STOP: original execution status constraint not found")
s = s.replace(old_status, new_status, 1)

marker = "\ndef _validate_uuid("
if marker not in s:
    raise SystemExit("STOP: migration insertion point not found")

migration = '''

def migrate_execution_schema(conn: sqlite3.Connection) -> None:
    """Safely extend execution status constraints while preserving all rows."""
    conn.execute("PRAGMA foreign_keys = ON")

    table = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type = 'table' AND name = 'execution_records'"
    ).fetchone()

    if table is None:
        conn.execute(EXECUTION_SCHEMA)
        return

    sql = (table[0] or "").lower()
    required = (
        "'cancel_requested'", "'cancelled'",
        "'timed_out'", "'recovery_required'",
    )
    if all(value in sql for value in required):
        return

    columns = (
        "execution_id, proposal_id, executor_id, action_type, "
        "target_ip, ttl_seconds, status, claimed_at, started_at, completed_at"
    )

    new_table_sql = EXECUTION_SCHEMA.replace(
        "CREATE TABLE IF NOT EXISTS execution_records",
        "CREATE TABLE execution_records_new",
        1,
    )

    try:
        conn.execute("BEGIN IMMEDIATE")
        conn.execute(new_table_sql)
        conn.execute(
            f"INSERT INTO execution_records_new ({columns}) "
            f"SELECT {columns} FROM execution_records"
        )
        conn.execute("DROP TABLE execution_records")
        conn.execute(
            "ALTER TABLE execution_records_new RENAME TO execution_records"
        )

        violations = conn.execute("PRAGMA foreign_key_check").fetchall()
        if violations:
            raise ExecutionIntegrityError(
                "Foreign-key violations detected during execution migration"
            )

        conn.commit()
    except Exception:
        conn.rollback()
        raise

'''
s = s.replace(marker, migration + marker, 1)
gateway.write_text(s)

h = history.read_text()
old_import = "    from app.services.execution_gateway import EXECUTION_SCHEMA"
new_import = "    from app.services.execution_gateway import migrate_execution_schema"
if old_import not in h:
    raise SystemExit("STOP: expected execution schema import not found")
h = h.replace(old_import, new_import, 1)

old_call = "        conn.executescript(EXECUTION_SCHEMA)"
if old_call not in h:
    raise SystemExit("STOP: expected execution schema initialization not found")
h = h.replace(old_call, "        migrate_execution_schema(conn)", 1)
history.write_text(h)

test_text = r'''

class TestExecutionStateMigration(unittest.TestCase):
    def setUp(self):
        import sqlite3
        from app.services.execution_gateway import migrate_execution_schema

        self.sqlite3 = sqlite3
        self.migrate = migrate_execution_schema
        self.conn = sqlite3.connect(":memory:")
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY
            );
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
            );
            INSERT INTO action_proposals VALUES ('proposal-1');
            INSERT INTO execution_records VALUES (
                'execution-1', 'proposal-1', 'test-executor',
                'notify', NULL, NULL, 'succeeded',
                '2026-01-01T00:00:00+00:00',
                '2026-01-01T00:00:01+00:00',
                '2026-01-01T00:00:02+00:00'
            );
        """)

    def tearDown(self):
        self.conn.close()

    def test_migration_preserves_existing_record(self):
        self.migrate(self.conn)
        row = self.conn.execute(
            "SELECT * FROM execution_records WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "execution-1")
        self.assertEqual(row[6], "succeeded")
        self.assertEqual(row[7], "2026-01-01T00:00:00+00:00")
        self.assertEqual(row[8], "2026-01-01T00:00:01+00:00")
        self.assertEqual(row[9], "2026-01-01T00:00:02+00:00")

    def test_new_states_are_accepted(self):
        self.migrate(self.conn)
        for state in (
            "cancel_requested", "cancelled",
            "timed_out", "recovery_required",
        ):
            self.conn.execute(
                "UPDATE execution_records SET status=? "
                "WHERE execution_id='execution-1'",
                (state,),
            )
            self.assertEqual(
                self.conn.execute(
                    "SELECT status FROM execution_records "
                    "WHERE execution_id='execution-1'"
                ).fetchone()[0],
                state,
            )

    def test_invalid_state_is_rejected(self):
        self.migrate(self.conn)
        with self.assertRaises(self.sqlite3.IntegrityError):
            self.conn.execute(
                "UPDATE execution_records SET status='invalid' "
                "WHERE execution_id='execution-1'"
            )

    def test_migration_is_idempotent(self):
        self.migrate(self.conn)
        self.migrate(self.conn)
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_records"
            ).fetchone()[0],
            1,
        )

    def test_foreign_key_integrity_is_preserved(self):
        self.migrate(self.conn)
        self.assertEqual(
            self.conn.execute("PRAGMA foreign_key_check").fetchall(),
            [],
        )

    def test_failed_migration_rolls_back(self):
        self.conn.execute("""
            CREATE TABLE execution_records_new (
                collision INTEGER
            )
        """)
        self.conn.commit()

        with self.assertRaises(self.sqlite3.OperationalError):
            self.migrate(self.conn)

        row = self.conn.execute(
            "SELECT status FROM execution_records "
            "WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "succeeded")

        original = self.conn.execute(
            "SELECT sql FROM sqlite_master "
            "WHERE type='table' AND name='execution_records'"
        ).fetchone()[0]
        self.assertIn("'failed'", original)
        self.assertNotIn("'cancelled'", original)
'''

existing = tests.read_text()
if "class TestExecutionStateMigration" in existing:
    raise SystemExit("STOP: migration tests already exist; no test changes made")
tests.write_text(existing + test_text)

print("SOURCE_CHANGES=APPLIED")
print("FILES=3")
PY

if [ $? -ne 0 ]; then
    echo "PATCH_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
    app/services/execution_gateway.py \
    app/services/analysis_history.py \
    tests/test_execution_gateway.py || exit 1

echo
echo "===== 3. TARGETED MIGRATION TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
    tests.test_execution_gateway.TestExecutionStateMigration -v || exit 1

echo
echo "===== 4. TARGETED EXECUTION GATEWAY TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
    tests.test_execution_gateway -v || exit 1

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
    -s tests -p 'test_*.py' -v
```

| Item | Result |
|---|---|
| Migration tests | 6 passed |
| Execution gateway tests | 28 passed |
| All tests | **144 passed** |

We confirmed that existing records and timestamps are kept, that the new four states can be registered, that invalid states are rejected, foreign key consistency, tolerance of double migration, and rollback when the migration fails. **The production DB has not been migrated yet.**

# Closing Notes

In Part 79 we put the execution gateway into a form usable with the production DB and hardened it.

| Item | Result |
|---|---|
| Production DB connection | three connection functions, and creating `execution_records` during initialization |
| When execution starts | re-checks the approval state and that the action type, IP and TTL match |
| Execution states | added `cancel_requested`, `cancelled`, `timed_out` and `recovery_required` (checked on a temporary DB) |
| Tests | all 144 passed |

In the next part, Part 80, we build the processing for cancellation, timeouts and recovery.
