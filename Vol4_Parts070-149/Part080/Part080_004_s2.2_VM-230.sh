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
