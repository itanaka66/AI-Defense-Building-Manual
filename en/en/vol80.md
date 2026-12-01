---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 80: Cancelling, Timing Out and Recovering Executions"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 80 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 79 we built a migration that adds `cancel_requested`, `cancelled`, `timed_out` and `recovery_required` to the execution states. Here we build the processing that moves executions into these states.

1. Cancelling an execution (withdrawing one not yet started, and requesting that a running one stop)
2. Detecting timeouts (without assuming that a running execution has "stopped")
3. Processing whereby the person in charge resolves an execution that has become `recovery_required`, giving a reason

Only `app/services/execution_gateway.py` and `tests/test_execution_gateway.py` change. The tests use only a temporary SQLite and do not touch the production DB, the API, services or external defensive actions.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root; run after moving to `/opt/ai-defense-manager`)

# Chapter 1: Cancelling an Execution

## 1.1 Design

Cancellation is split into two steps, because a stop request alone cannot confirm that the external processing has stopped.

| Current state | After cancellation | Condition |
|---|---|---|
| `claimed` (not started) | `cancelled` | — |
| `executing` (running) | `cancel_requested` | only records the stop request |
| `cancel_requested` | `cancelled` | only when the same executor confirms the stop |
| Finished states | rejected | — |

Cancellation requests and confirmations are kept in the audit log, and operations by anyone other than the executor are rejected.

## 1.2 Checking the Current Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY FUNCTION LAYOUT ====="
grep -nE '^def |^class ' app/services/execution_gateway.py

echo
echo "===== 2. EXECUTION GATEWAY IMPLEMENTATION ====="
sed -n '90,430p' app/services/execution_gateway.py

echo
echo "===== 3. EXECUTION TESTS ====="
sed -n '1,350p' tests/test_execution_gateway.py
```

## 1.3 Building and Testing It

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY CANCELLATION IMPLEMENTATION ====="
python3 - <<'PY'
from pathlib import Path

gateway = Path("app/services/execution_gateway.py")
tests = Path("tests/test_execution_gateway.py")

s = gateway.read_text()
marker = "\ndef claim_execution_from_database("
if s.count(marker) != 1:
    raise SystemExit("GATEWAY_INSERT_MARKER_INVALID")

implementation = '''

def request_execution_cancel(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
) -> dict:
    """Request cancellation; this does not prove an executing action has stopped."""
    execution_id = _validate_uuid(execution_id, "execution_id")
    executor_id = _validate_executor(executor_id)

    try:
        conn.execute("BEGIN IMMEDIATE")
        row = conn.execute(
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

        current_status = row["status"]
        if current_status == "claimed":
            status = "cancelled"
            completed_at = datetime.now(timezone.utc).isoformat()
            audit_action = "execution_cancelled"
        elif current_status == "executing":
            status = "cancel_requested"
            completed_at = None
            audit_action = "execution_cancel_requested"
        else:
            raise ExecutionConflictError(
                f"Execution cannot be cancelled from {current_status} state"
            )

        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = ?, completed_at = ?
            WHERE execution_id = ? AND status = ?
            """,
            (status, completed_at, execution_id, current_status),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError("Execution state changed concurrently")

        _audit(conn, executor_id, audit_action, execution_id)
        conn.commit()
        return {
            "execution_id": execution_id,
            "status": status,
            "completed_at": completed_at,
        }

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise


def confirm_execution_cancel(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
) -> dict:
    """Record executor confirmation that the executing operation has stopped."""
    execution_id = _validate_uuid(execution_id, "execution_id")
    executor_id = _validate_executor(executor_id)

    try:
        conn.execute("BEGIN IMMEDIATE")
        row = conn.execute(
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
        if row["status"] != "cancel_requested":
            raise ExecutionConflictError(
                "Execution has no outstanding cancellation request"
            )

        completed_at = datetime.now(timezone.utc).isoformat()
        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = 'cancelled', completed_at = ?
            WHERE execution_id = ? AND status = 'cancel_requested'
            """,
            (completed_at, execution_id),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError("Execution state changed concurrently")

        _audit(conn, executor_id, "execution_cancelled_confirmed", execution_id)
        conn.commit()
        return {
            "execution_id": execution_id,
            "status": "cancelled",
            "completed_at": completed_at,
        }

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise

'''
s = s.replace(marker, implementation + marker)

wrapper_marker = "\ndef start_execution_from_database("
if s.count(wrapper_marker) != 1:
    raise SystemExit("GATEWAY_WRAPPER_MARKER_INVALID")

wrappers = '''

def request_execution_cancel_from_database(
    execution_id: str, executor_id: str
) -> dict:
    """Request cancellation using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return request_execution_cancel(conn, execution_id, executor_id)


def confirm_execution_cancel_from_database(
    execution_id: str, executor_id: str
) -> dict:
    """Confirm cancellation using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return confirm_execution_cancel(conn, execution_id, executor_id)

'''
s = s.replace(wrapper_marker, wrappers + wrapper_marker)
gateway.write_text(s)

t = tests.read_text()
old_import = '''    finish_execution,
    initialize_execution_schema,
    start_execution,
)'''
new_import = '''    finish_execution,
    initialize_execution_schema,
    start_execution,
    request_execution_cancel,
    confirm_execution_cancel,
)'''
if t.count(old_import) != 1:
    raise SystemExit("TEST_IMPORT_MARKER_INVALID")
t = t.replace(old_import, new_import)

test_class = '''

class TestExecutionCancellation(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
            );
            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                decision TEXT NOT NULL
            );
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            );
        """)
        initialize_execution_schema(self.conn)
        self.proposal_id = str(uuid4())
        self.executor_id = "cancel-test-executor"
        self.conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval
            ) VALUES (?, 'approved', 'temporary_block_ip', '8.8.8.8', 300, 1)
            """,
            (self.proposal_id,),
        )
        self.conn.execute(
            """
            INSERT INTO action_approvals (approval_id, proposal_id, decision)
            VALUES (?, ?, 'approved')
            """,
            (str(uuid4()), self.proposal_id),
        )
        self.conn.commit()

    def tearDown(self):
        self.conn.close()

    def claim(self):
        return claim_execution(self.conn, self.proposal_id, self.executor_id)

    def test_claimed_execution_can_be_cancelled_directly(self):
        claimed = self.claim()
        result = request_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        self.assertEqual(result["status"], "cancelled")
        row = self.conn.execute(
            "SELECT status, completed_at FROM execution_records"
        ).fetchone()
        self.assertEqual(row["status"], "cancelled")
        self.assertIsNotNone(row["completed_at"])
        self.assertEqual(
            self.conn.execute("SELECT action FROM audit_logs ORDER BY audit_id")
            .fetchall()[-1]["action"],
            "execution_cancelled",
        )

    def test_executing_cancel_only_records_request(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        result = request_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        self.assertEqual(result["status"], "cancel_requested")
        row = self.conn.execute(
            "SELECT status, completed_at FROM execution_records"
        ).fetchone()
        self.assertEqual(row["status"], "cancel_requested")
        self.assertIsNone(row["completed_at"])

    def test_cancel_request_requires_executor_confirmation(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        request_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        result = confirm_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        self.assertEqual(result["status"], "cancelled")
        self.assertIsNotNone(result["completed_at"])

    def test_wrong_executor_cannot_request_cancel(self):
        claimed = self.claim()
        with self.assertRaises(ExecutionIntegrityError):
            request_execution_cancel(
                self.conn, claimed["execution_id"], "other-executor"
            )
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_wrong_executor_cannot_confirm_cancel(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        request_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        with self.assertRaises(ExecutionIntegrityError):
            confirm_execution_cancel(
                self.conn, claimed["execution_id"], "other-executor"
            )
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "cancel_requested",
        )

    def test_confirm_requires_outstanding_cancel_request(self):
        claimed = self.claim()
        with self.assertRaises(ExecutionConflictError):
            confirm_execution_cancel(
                self.conn, claimed["execution_id"], self.executor_id
            )

    def test_duplicate_cancel_request_is_rejected(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        request_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        with self.assertRaises(ExecutionConflictError):
            request_execution_cancel(
                self.conn, claimed["execution_id"], self.executor_id
            )

    def test_completed_execution_cannot_be_cancelled(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        finish_execution(
            self.conn, claimed["execution_id"], self.executor_id, True
        )
        with self.assertRaises(ExecutionConflictError):
            request_execution_cancel(
                self.conn, claimed["execution_id"], self.executor_id
            )

    def test_failed_execution_cannot_be_cancelled(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        finish_execution(
            self.conn, claimed["execution_id"], self.executor_id, False
        )
        with self.assertRaises(ExecutionConflictError):
            request_execution_cancel(
                self.conn, claimed["execution_id"], self.executor_id
            )

    def test_cancellation_transitions_are_audited(self):
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], self.executor_id)
        request_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        confirm_execution_cancel(
            self.conn, claimed["execution_id"], self.executor_id
        )
        actions = [
            row["action"]
            for row in self.conn.execute(
                "SELECT action FROM audit_logs ORDER BY audit_id"
            ).fetchall()
        ]
        self.assertEqual(
            actions,
            [
                "execution_claimed",
                "execution_started",
                "execution_cancel_requested",
                "execution_cancelled_confirmed",
            ],
        )

'''
if "class TestExecutionCancellation" in t:
    raise SystemExit("CANCELLATION_TESTS_ALREADY_PRESENT")
tests.write_text(t + test_class)

print("SOURCE_CHANGES=APPLIED")
print("FILES=app/services/execution_gateway.py,tests/test_execution_gateway.py")
PY

PATCH_STATUS=$?
if [ "$PATCH_STATUS" -ne 0 ]; then
    echo "PATCH_FAILED=$PATCH_STATUS"
    exit "$PATCH_STATUS"
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 3. CANCELLATION TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionCancellation -v || exit 1

echo
echo "===== 4. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
```

| Item | Result |
|---|---|
| Python compile | passed |
| Cancellation tests | 10 passed |
| All tests | **154 passed** |

> **Caution:** At this stage, there is no mechanism that proves the executor really stopped the external processing. It records the confirmation the executor reports.

# Chapter 2: Timeouts

## 2.1 Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION STATE SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== 2. EXECUTION STATE TRANSITIONS ====="
sed -n '180,490p' app/services/execution_gateway.py

echo
echo "===== 3. TIMEOUT / RECOVERY REFERENCES ====="
grep -RInE 'timeout|timed_out|recovery_required|heartbeat|lease|claimed_at|started_at|completed_at' \
  app tests --include='*.py' | head -250

echo
echo "===== 4. EXECUTION TEST CLASS LAYOUT ====="
grep -nE '^class |^    def test_' tests/test_execution_gateway.py
```

Timeouts are handled as follows.

| Current state | After the deadline passes | Reason |
|---|---|---|
| `claimed` | `timed_out` | execution had not started, so no external processing was done |
| `executing` | `recovery_required` | it is not judged to have stopped |
| `cancel_requested` | `recovery_required` | the stop has not been confirmed |

`recovery_required` is not automatically changed to `failed` or `cancelled`. Judgments and transitions are kept in the audit log, and times are compared in UTC. The table has no dedicated deadline column, so `claimed_at`, `started_at` and a timeout in seconds passed as a function argument are used, and the DB schema is not changed.

## 2.2 Building and Testing It

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY TIMEOUT AND RECOVERY IMPLEMENTATION ====="
python3 - <<'PY'
from pathlib import Path

gateway = Path("app/services/execution_gateway.py")
tests = Path("tests/test_execution_gateway.py")

s = gateway.read_text()
marker = "\ndef claim_execution_from_database("
if s.count(marker) != 1:
    raise SystemExit("GATEWAY_INSERT_MARKER_INVALID")

implementation = '''

def expire_stale_executions(
    conn: sqlite3.Connection,
    claimed_timeout_seconds: int,
    executing_timeout_seconds: int,
    now: datetime | None = None,
) -> dict:
    """
    Move stale executions into timeout/recovery states.

    A claimed timeout means execution never started.
    An executing/cancel_requested timeout requires recovery; it does not
    establish that an external operation stopped.
    """
    for name, value in (
        ("claimed_timeout_seconds", claimed_timeout_seconds),
        ("executing_timeout_seconds", executing_timeout_seconds),
    ):
        if isinstance(value, bool) or not isinstance(value, int) or value <= 0:
            raise ValueError(f"{name} must be a positive integer")

    if now is None:
        now = datetime.now(timezone.utc)
    if not isinstance(now, datetime) or now.tzinfo is None or now.utcoffset() is None:
        raise ValueError("now must be a timezone-aware datetime")

    now = now.astimezone(timezone.utc)
    now_text = now.isoformat()
    transitions = {"timed_out": [], "recovery_required": []}

    try:
        conn.execute("BEGIN IMMEDIATE")
        rows = conn.execute(
            """
            SELECT execution_id, executor_id, status, claimed_at, started_at
            FROM execution_records
            WHERE status IN ('claimed', 'executing', 'cancel_requested')
            ORDER BY claimed_at, execution_id
            """
        ).fetchall()

        for row in rows:
            status = row["status"]

            if status == "claimed":
                timestamp_text = row["claimed_at"]
                timeout_seconds = claimed_timeout_seconds
                new_status = "timed_out"
                audit_action = "execution_timed_out"
            else:
                timestamp_text = row["started_at"]
                timeout_seconds = executing_timeout_seconds
                new_status = "recovery_required"
                audit_action = "execution_recovery_required"

            if not timestamp_text:
                raise ExecutionIntegrityError(
                    f"Missing timestamp for execution {row['execution_id']}"
                )

            try:
                reference_time = datetime.fromisoformat(timestamp_text)
            except (TypeError, ValueError) as exc:
                raise ExecutionIntegrityError(
                    f"Invalid timestamp for execution {row['execution_id']}"
                ) from exc

            if reference_time.tzinfo is None or reference_time.utcoffset() is None:
                raise ExecutionIntegrityError(
                    f"Naive timestamp for execution {row['execution_id']}"
                )

            elapsed = (now - reference_time.astimezone(timezone.utc)).total_seconds()
            if elapsed < timeout_seconds:
                continue

            if new_status == "timed_out":
                updated = conn.execute(
                    """
                    UPDATE execution_records
                    SET status = 'timed_out', completed_at = ?
                    WHERE execution_id = ? AND status = 'claimed'
                    """,
                    (now_text, row["execution_id"]),
                )
            else:
                updated = conn.execute(
                    """
                    UPDATE execution_records
                    SET status = 'recovery_required'
                    WHERE execution_id = ? AND status = ?
                    """,
                    (row["execution_id"], status),
                )

            if updated.rowcount != 1:
                raise ExecutionConflictError(
                    "Execution state changed during timeout processing"
                )

            _audit(
                conn,
                "execution-timeout-monitor",
                audit_action,
                row["execution_id"],
            )
            transitions[new_status].append(row["execution_id"])

        conn.commit()
        return transitions

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise


def expire_stale_executions_from_database(
    claimed_timeout_seconds: int,
    executing_timeout_seconds: int,
    now: datetime | None = None,
) -> dict:
    """Run timeout detection using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return expire_stale_executions(
            conn,
            claimed_timeout_seconds,
            executing_timeout_seconds,
            now,
        )

'''

s = s.replace(marker, implementation + marker)
gateway.write_text(s)

t = tests.read_text()
old_import = '''    confirm_execution_cancel,
)'''
new_import = '''    confirm_execution_cancel,
    expire_stale_executions,
)'''
if t.count(old_import) != 1:
    raise SystemExit("TEST_IMPORT_MARKER_INVALID")
t = t.replace(old_import, new_import)

test_class = '''

class TestExecutionTimeoutRecovery(unittest.TestCase):
    def setUp(self):
        from datetime import datetime, timezone, timedelta

        self.datetime = datetime
        self.timezone = timezone
        self.timedelta = timedelta
        self.now = datetime(2026, 11, 27, 12, 0, tzinfo=timezone.utc)

        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
            );
            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                decision TEXT NOT NULL
            );
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            );
        """)
        initialize_execution_schema(self.conn)

    def tearDown(self):
        self.conn.close()

    def add_execution(self, status, claimed_at, started_at=None):
        proposal_id = str(uuid4())
        execution_id = str(uuid4())
        self.conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval
            ) VALUES (?, 'approved', 'temporary_block_ip', '8.8.8.8', 300, 1)
            """,
            (proposal_id,),
        )
        self.conn.execute(
            """
            INSERT INTO action_approvals (approval_id, proposal_id, decision)
            VALUES (?, ?, 'approved')
            """,
            (str(uuid4()), proposal_id),
        )
        self.conn.execute(
            """
            INSERT INTO execution_records (
                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at, started_at
            ) VALUES (?, ?, 'timeout-test-executor', 'temporary_block_ip',
                      '8.8.8.8', 300, ?, ?, ?)
            """,
            (execution_id, proposal_id, status, claimed_at, started_at),
        )
        self.conn.commit()
        return execution_id

    def test_stale_claimed_execution_becomes_timed_out(self):
        old = (self.now - self.timedelta(seconds=301)).isoformat()
        execution_id = self.add_execution("claimed", old)

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )

        self.assertEqual(result["timed_out"], [execution_id])
        row = self.conn.execute(
            "SELECT status, completed_at FROM execution_records"
        ).fetchone()
        self.assertEqual(row["status"], "timed_out")
        self.assertEqual(row["completed_at"], self.now.isoformat())

    def test_fresh_claimed_execution_is_not_timed_out(self):
        recent = (self.now - self.timedelta(seconds=299)).isoformat()
        execution_id = self.add_execution("claimed", recent)

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )

        self.assertEqual(result["timed_out"], [])
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records WHERE execution_id = ?",
                (execution_id,),
            ).fetchone()["status"],
            "claimed",
        )

    def test_stale_executing_execution_requires_recovery(self):
        claimed = (self.now - self.timedelta(seconds=700)).isoformat()
        started = (self.now - self.timedelta(seconds=601)).isoformat()
        execution_id = self.add_execution("executing", claimed, started)

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )

        self.assertEqual(result["recovery_required"], [execution_id])
        row = self.conn.execute(
            "SELECT status, completed_at FROM execution_records"
        ).fetchone()
        self.assertEqual(row["status"], "recovery_required")
        self.assertIsNone(row["completed_at"])

    def test_stale_cancel_requested_execution_requires_recovery(self):
        claimed = (self.now - self.timedelta(seconds=700)).isoformat()
        started = (self.now - self.timedelta(seconds=601)).isoformat()
        execution_id = self.add_execution("cancel_requested", claimed, started)

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )

        self.assertEqual(result["recovery_required"], [execution_id])
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records WHERE execution_id = ?",
                (execution_id,),
            ).fetchone()["status"],
            "recovery_required",
        )

    def test_timeout_detection_is_idempotent(self):
        old = (self.now - self.timedelta(seconds=301)).isoformat()
        execution_id = self.add_execution("claimed", old)

        first = expire_stale_executions(self.conn, 300, 600, self.now)
        second = expire_stale_executions(self.conn, 300, 600, self.now)

        self.assertEqual(first["timed_out"], [execution_id])
        self.assertEqual(second["timed_out"], [])
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_timeout_transitions_are_audited(self):
        old_claim = (self.now - self.timedelta(seconds=301)).isoformat()
        old_start = (self.now - self.timedelta(seconds=601)).isoformat()
        self.add_execution("claimed", old_claim)
        self.add_execution(
            "executing",
            (self.now - self.timedelta(seconds=700)).isoformat(),
            old_start,
        )

        expire_stale_executions(self.conn, 300, 600, self.now)

        actions = [
            row["action"]
            for row in self.conn.execute(
                "SELECT action FROM audit_logs ORDER BY audit_id"
            ).fetchall()
        ]
        self.assertEqual(
            actions,
            [
                "execution_timed_out",
                "execution_recovery_required",
            ],
        )

    def test_timeout_threshold_is_inclusive(self):
        old = (self.now - self.timedelta(seconds=300)).isoformat()
        execution_id = self.add_execution("claimed", old)

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )
        self.assertEqual(result["timed_out"], [execution_id])

    def test_timezone_offsets_are_normalized(self):
        # 13:00 at UTC+1 is exactly 12:00 UTC.
        local_now = self.datetime(
            2026, 11, 27, 13, 0, tzinfo=self.timezone(
                self.timedelta(hours=1)
            )
        )
        claimed = (self.now - self.timedelta(seconds=301)).isoformat()
        execution_id = self.add_execution("claimed", claimed)

        result = expire_stale_executions(
            self.conn, 300, 600, local_now
        )
        self.assertEqual(result["timed_out"], [execution_id])

    def test_invalid_timeout_values_are_rejected(self):
        for value in (0, -1, True, 1.5, "300"):
            with self.subTest(value=value):
                with self.assertRaises(ValueError):
                    expire_stale_executions(
                        self.conn, value, 600, self.now
                    )

    def test_naive_now_is_rejected(self):
        with self.assertRaises(ValueError):
            expire_stale_executions(
                self.conn,
                300,
                600,
                self.datetime(2026, 11, 27, 12, 0),
            )

    def test_missing_start_timestamp_rolls_back_all_transitions(self):
        old_claim = (self.now - self.timedelta(seconds=301)).isoformat()
        self.add_execution("claimed", old_claim)
        self.add_execution("executing", old_claim, None)

        with self.assertRaises(ExecutionIntegrityError):
            expire_stale_executions(self.conn, 300, 600, self.now)

        statuses = [
            row["status"]
            for row in self.conn.execute(
                "SELECT status FROM execution_records ORDER BY claimed_at"
            ).fetchall()
        ]
        self.assertEqual(statuses, ["claimed", "executing"])
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            0,
        )

    def test_recovery_required_is_not_automatically_resolved(self):
        old = (self.now - self.timedelta(seconds=601)).isoformat()
        self.add_execution("recovery_required", old, old)

        result = expire_stale_executions(
            self.conn, 300, 600, self.now
        )

        self.assertEqual(result["recovery_required"], [])
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()[0],
            "recovery_required",
        )

'''
if "class TestExecutionTimeoutRecovery" in t:
    raise SystemExit("TIMEOUT_TESTS_ALREADY_PRESENT")
tests.write_text(t + test_class)

print("SOURCE_CHANGES=APPLIED")
print("FILES=app/services/execution_gateway.py,tests/test_execution_gateway.py")
PY

PATCH_STATUS=$?
if [ "$PATCH_STATUS" -ne 0 ]; then
    echo "PATCH_FAILED=$PATCH_STATUS"
    exit "$PATCH_STATUS"
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 3. TIMEOUT / RECOVERY TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionTimeoutRecovery -v || exit 1

echo
echo "===== 4. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
```

11 timeout transition tests passed and just 1 failed. The implementation processes in order of `claimed_at`, so the order of the audit log differed from the registration order the test assumed. The order of the records itself is not a problem, so we fix the test to check the content of the recorded operations rather than their order.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. FIX AUDIT ASSERTION ORDER ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_execution_gateway.py")
s = p.read_text()

old = '''        self.assertEqual(
            actions,
            [
                "execution_timed_out",
                "execution_recovery_required",
            ],
        )
'''

new = '''        self.assertCountEqual(
            actions,
            [
                "execution_timed_out",
                "execution_recovery_required",
            ],
        )
'''

if s.count(old) != 1:
    raise SystemExit("EXPECTED_ASSERTION_NOT_FOUND_OR_NOT_UNIQUE")

p.write_text(s.replace(old, new))
print("TEST_ASSERTION_UPDATED=YES")
PY

echo
echo "===== 2. TARGETED TIMEOUT / RECOVERY TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionTimeoutRecovery -v || exit 1

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
```

| Item | Result |
|---|---|
| Timeout and recovery tests | 12 passed |
| All tests | **166 passed** |

We also checked the audit log, prevention of double execution, comparison in UTC, and transaction rollback on errors.

> **Caution:** What was built here is only the function that finds expired executions. The timer that runs it on a schedule is built in Part 83.

# Chapter 3: Resolving Recovery

## 3.1 Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. RECOVERY STATE AND EXECUTION FUNCTIONS ====="
grep -nE '^def |recovery_required|timed_out|cancel_requested|cancelled|_audit' \
  app/services/execution_gateway.py

echo
echo "===== 2. AUDIT LOG IMPLEMENTATION ====="
grep -n -A35 -B8 '^def _audit' app/services/execution_gateway.py

echo
echo "===== 3. RECOVERY-RELATED TESTS ====="
grep -n -A12 -B5 -E 'recovery_required|timeout|cancel' \
  tests/test_execution_gateway.py

echo
echo "===== 4. EXECUTION DATABASE WRAPPERS ====="
sed -n '520,760p' app/services/execution_gateway.py

echo
echo "===== 5. AUDIT TABLE DEFINITION (SOURCE ONLY) ====="
grep -n -A24 -B5 'CREATE TABLE.*audit_logs' \
  app/services/analysis_history.py
```

The current recovery processing had no way to record "who checked what, and why they judged recovery complete". We set the following conditions.

1. Only executions in `recovery_required` can be resolved
2. Record the ID of the person in charge of recovery, separate from the original executor (an ID identical to the original executor is rejected)
3. Make the recovery reason mandatory, and reject empty or overly long input
4. Require an explicit confirmation that the state of the external operation has been checked
5. Limit the resolution to one of `succeeded`, `failed` or `cancelled`
6. Keep the resolution in the audit log (`audit_logs.reason`) and reject double resolutions

## 3.2 Building and Testing It

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY RECOVERY RESOLUTION ====="
python3 - <<'PY'
from pathlib import Path

gateway = Path("app/services/execution_gateway.py")
tests = Path("tests/test_execution_gateway.py")

s = gateway.read_text()
marker = "\ndef expire_stale_executions("
if s.count(marker) != 1:
    raise SystemExit("GATEWAY_INSERT_MARKER_INVALID")

implementation = '''

def resolve_execution_recovery(
    conn: sqlite3.Connection,
    execution_id: str,
    recovery_actor: str,
    resolution: str,
    reason: str,
    external_state_confirmed: bool,
) -> dict:
    """
    Record an independently assigned recovery decision.

    This records the recovery operator's confirmation; it does not inspect
    or independently verify external defensive-system state.
    """
    execution_id = _validate_uuid(execution_id, "execution_id")
    recovery_actor = _validate_executor(recovery_actor)

    if resolution not in ("succeeded", "failed", "cancelled"):
        raise ValueError("Unsupported recovery resolution")
    if external_state_confirmed is not True:
        raise ValueError("External state confirmation is required")
    if not isinstance(reason, str):
        raise ValueError("Recovery reason must be text")

    reason = reason.strip()
    if not reason or len(reason) > 1000:
        raise ValueError("Recovery reason must contain 1 to 1000 characters")
    if any(ord(char) < 32 and char not in "\\\\t" for char in reason):
        raise ValueError("Recovery reason contains control characters")

    try:
        conn.execute("BEGIN IMMEDIATE")
        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")
        if row["status"] != "recovery_required":
            raise ExecutionConflictError(
                "Execution is not awaiting recovery resolution"
            )
        if row["executor_id"] == recovery_actor:
            raise ExecutionIntegrityError(
                "Recovery must be performed by a different operator"
            )

        # The recovery reason is persisted in the existing audit_logs.reason
        # column. Do not silently discard it on databases lacking that column.
        columns = {
            item["name"]
            for item in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
        }
        if "reason" not in columns:
            raise ExecutionIntegrityError(
                "Audit log reason column is unavailable"
            )

        completed_at = datetime.now(timezone.utc).isoformat()
        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = ?, completed_at = ?
            WHERE execution_id = ? AND status = 'recovery_required'
            """,
            (resolution, completed_at, execution_id),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError(
                "Recovery state changed concurrently"
            )

        conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, ?, 'execution', ?, ?)
            """,
            (
                completed_at,
                recovery_actor,
                f"execution_recovery_resolved_{resolution}",
                execution_id,
                reason,
            ),
        )

        conn.commit()
        return {
            "execution_id": execution_id,
            "status": resolution,
            "recovery_actor": recovery_actor,
            "completed_at": completed_at,
        }

    except (
        ExecutionIntegrityError,
        ExecutionConflictError,
        ValueError,
    ):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise


def resolve_execution_recovery_from_database(
    execution_id: str,
    recovery_actor: str,
    resolution: str,
    reason: str,
    external_state_confirmed: bool,
) -> dict:
    """Resolve a recovery-required execution using the configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return resolve_execution_recovery(
            conn,
            execution_id,
            recovery_actor,
            resolution,
            reason,
            external_state_confirmed,
        )

'''

s = s.replace(marker, implementation + marker)
gateway.write_text(s)

t = tests.read_text()
old_import = '''    expire_stale_executions,
)'''
new_import = '''    expire_stale_executions,
    resolve_execution_recovery,
)'''
if t.count(old_import) != 1:
    raise SystemExit("TEST_IMPORT_MARKER_INVALID")
t = t.replace(old_import, new_import)

test_class = '''

class TestExecutionRecoveryResolution(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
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
        initialize_execution_schema(self.conn)

        self.proposal_id = str(uuid4())
        self.execution_id = str(uuid4())
        self.executor_id = "original-executor"
        self.recovery_actor = "independent-recovery-operator"

        self.conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval
            ) VALUES (?, 'approved', 'temporary_block_ip', '8.8.8.8', 300, 1)
            """,
            (self.proposal_id,),
        )
        self.conn.execute(
            """
            INSERT INTO execution_records (
                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at, started_at
            ) VALUES (?, ?, ?, 'temporary_block_ip', '8.8.8.8',
                      300, 'recovery_required',
                      '2026-11-27T10:00:00+00:00',
                      '2026-11-27T10:01:00+00:00')
            """,
            (self.execution_id, self.proposal_id, self.executor_id),
        )
        self.conn.commit()

    def tearDown(self):
        self.conn.close()

    def resolve(self, resolution="succeeded"):
        return resolve_execution_recovery(
            self.conn,
            self.execution_id,
            self.recovery_actor,
            resolution,
            "External state checked by independent operator",
            True,
        )

    def test_recovery_can_be_resolved_as_succeeded(self):
        result = self.resolve("succeeded")
        self.assertEqual(result["status"], "succeeded")
        self.assertIsNotNone(result["completed_at"])

    def test_recovery_can_be_resolved_as_failed(self):
        result = self.resolve("failed")
        self.assertEqual(result["status"], "failed")

    def test_recovery_can_be_resolved_as_cancelled(self):
        result = self.resolve("cancelled")
        self.assertEqual(result["status"], "cancelled")

    def test_resolution_requires_different_operator(self):
        with self.assertRaises(ExecutionIntegrityError):
            resolve_execution_recovery(
                self.conn,
                self.execution_id,
                self.executor_id,
                "succeeded",
                "Verified",
                True,
            )
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()[0],
            "recovery_required",
        )

    def test_external_confirmation_is_mandatory(self):
        with self.assertRaises(ValueError):
            resolve_execution_recovery(
                self.conn,
                self.execution_id,
                self.recovery_actor,
                "succeeded",
                "Verified",
                False,
            )

    def test_reason_is_required_and_limited(self):
        for reason in ("", "   ", "x" * 1001):
            with self.subTest(reason_length=len(reason)):
                with self.assertRaises(ValueError):
                    resolve_execution_recovery(
                        self.conn,
                        self.execution_id,
                        self.recovery_actor,
                        "succeeded",
                        reason,
                        True,
                    )
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()[0],
            "recovery_required",
        )

    def test_unsupported_resolution_is_rejected(self):
        with self.assertRaises(ValueError):
            self.resolve("timed_out")

    def test_resolution_reason_and_actor_are_audited(self):
        self.resolve("cancelled")
        row = self.conn.execute(
            """
            SELECT actor, action, target_type, target_id, reason
            FROM audit_logs
            """
        ).fetchone()
        self.assertEqual(row["actor"], self.recovery_actor)
        self.assertEqual(
            row["action"],
            "execution_recovery_resolved_cancelled",
        )
        self.assertEqual(row["target_type"], "execution")
        self.assertEqual(row["target_id"], self.execution_id)
        self.assertEqual(
            row["reason"],
            "External state checked by independent operator",
        )

    def test_duplicate_resolution_is_rejected(self):
        self.resolve()
        with self.assertRaises(ExecutionConflictError):
            self.resolve("failed")
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_missing_audit_reason_column_rolls_back(self):
        self.conn.execute("ALTER TABLE audit_logs RENAME TO audit_logs_old")
        self.conn.execute("""
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            )
        """)
        self.conn.execute("DROP TABLE audit_logs_old")
        self.conn.commit()

        with self.assertRaises(ExecutionIntegrityError):
            self.resolve()

        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()[0],
            "recovery_required",
        )

'''

if "class TestExecutionRecoveryResolution" in t:
    raise SystemExit("RECOVERY_TESTS_ALREADY_PRESENT")
t += test_class
tests.write_text(t)

print("SOURCE_CHANGES=APPLIED")
print("FILES=app/services/execution_gateway.py,tests/test_execution_gateway.py")
PY

PATCH_STATUS=$?
if [ "$PATCH_STATUS" -ne 0 ]; then
    echo "PATCH_FAILED=$PATCH_STATUS"
    exit "$PATCH_STATUS"
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 3. RECOVERY RESOLUTION TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionRecoveryResolution -v || exit 1

echo
echo "===== 4. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
```

| Item | Result |
|---|---|
| Syntax check | passed |
| Recovery resolution tests | 10 passed |
| All tests | **176 passed** |
| DB rollback, rejection of double resolution, recording of the reason and person in charge | passed |

> **Caution:** Merely passing the ID of the person in charge to a service function does not authenticate who they are. The mechanism that determines the person in charge from a token with the `recovery` scope in the API is built in Part 81.

# Closing Notes

In Part 80 we built the processing for cancelling, timing out and recovering executions.

| Processing | Transitions |
|---|---|
| Cancellation | `claimed → cancelled`, `executing → cancel_requested → cancelled` |
| Timeout | `claimed → timed_out`, `executing` and `cancel_requested → recovery_required` |
| Resolving recovery | `recovery_required → succeeded`, `failed` or `cancelled` (a different person in charge, a reason and a confirmation are required) |
| Tests | all 176 passed |

In the next part, Part 81, we build the recovery API and tokens with the `recovery` scope.
