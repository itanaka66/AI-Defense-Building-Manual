# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 80 — Chapter 3: Resolving Recovery
# Section: 3.2 Building and Testing It
# Run on: VM 230
# Script 2 of chapter 3 in this part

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
