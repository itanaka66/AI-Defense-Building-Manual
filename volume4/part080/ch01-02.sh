# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 80 — Chapter 1: Cancelling an Execution
# Section: 1.3 Building and Testing It
# Run on: VM 230
# Script 2 of chapter 1 in this part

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
