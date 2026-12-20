# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 3: The Execution Gateway
# Section: 3.4 Building and Testing It
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

cat > app/services/execution_gateway.py <<'PY'
"""Approval-gated execution state management.

This module never performs external defensive actions. Callers must supply
an explicit SQLite connection; no production database is opened implicitly.
"""

import sqlite3
from datetime import datetime, timezone
from ipaddress import ip_address
from uuid import UUID, uuid4


EXECUTION_SCHEMA = """
CREATE TABLE IF NOT EXISTS execution_records (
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
    FOREIGN KEY (proposal_id) REFERENCES action_proposals(proposal_id)
);
"""


class ExecutionGatewayError(RuntimeError):
    pass


class ProposalNotApprovedError(ExecutionGatewayError):
    pass


class ExecutionConflictError(ExecutionGatewayError):
    pass


class ExecutionIntegrityError(ExecutionGatewayError):
    pass


def initialize_execution_schema(conn: sqlite3.Connection) -> None:
    """Create the execution table on the explicitly supplied database."""
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript(EXECUTION_SCHEMA)


def _validate_uuid(value: str, field: str) -> str:
    try:
        return str(UUID(str(value)))
    except (ValueError, TypeError, AttributeError) as exc:
        raise ValueError(f"{field} must be a valid UUID") from exc


def _validate_executor(executor_id: str) -> str:
    if not isinstance(executor_id, str):
        raise ValueError("executor_id must be a string")
    value = executor_id.strip()
    if not value or len(value) > 128:
        raise ValueError("executor_id must contain 1 to 128 characters")
    if any(ord(char) < 32 or ord(char) == 127 for char in value):
        raise ValueError("executor_id contains control characters")
    return value


def _validate_action(row: sqlite3.Row) -> None:
    action_type = row["action_type"]
    target_ip = row["target_ip"]
    ttl_seconds = row["ttl_seconds"]

    if action_type not in {"notify", "collect_evidence", "temporary_block_ip"}:
        raise ExecutionIntegrityError("Unsupported action type")

    if row["requires_human_approval"] != 1:
        raise ExecutionIntegrityError("Human approval is not enforced")

    if action_type == "temporary_block_ip":
        if not isinstance(target_ip, str):
            raise ExecutionIntegrityError("IP blocking requires a target IP")
        try:
            parsed_ip = ip_address(target_ip)
        except ValueError as exc:
            raise ExecutionIntegrityError("Invalid target IP") from exc
        if not parsed_ip.is_global:
            raise ExecutionIntegrityError("Target IP must be globally routable")
        if isinstance(ttl_seconds, bool) or not isinstance(ttl_seconds, int):
            raise ExecutionIntegrityError("IP blocking requires an integer TTL")
        if not 1 <= ttl_seconds <= 900:
            raise ExecutionIntegrityError("TTL must be between 1 and 900 seconds")
    elif target_ip is not None or ttl_seconds is not None:
        raise ExecutionIntegrityError(
            "Non-blocking actions cannot contain IP or TTL metadata"
        )


def _audit(
    conn: sqlite3.Connection,
    actor: str,
    action: str,
    execution_id: str,
) -> None:
    conn.execute(
        """
        INSERT INTO audit_logs (
            occurred_at, actor, action, target_type, target_id
        ) VALUES (?, ?, ?, 'execution', ?)
        """,
        (
            datetime.now(timezone.utc).isoformat(),
            actor,
            action,
            execution_id,
        ),
    )


def claim_execution(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
) -> dict:
    """Atomically claim one approved proposal; performs no external action."""
    proposal_id = _validate_uuid(proposal_id, "proposal_id")
    executor_id = _validate_executor(executor_id)

    try:
        conn.execute("BEGIN IMMEDIATE")

        row = conn.execute(
            """
            SELECT p.proposal_id, p.status, p.action_type, p.target_ip,
                   p.ttl_seconds, p.requires_human_approval, a.decision
            FROM action_proposals AS p
            JOIN action_approvals AS a ON a.proposal_id = p.proposal_id
            WHERE p.proposal_id = ?
            """,
            (proposal_id,),
        ).fetchone()

        if row is None:
            raise ProposalNotApprovedError("Proposal or approval record not found")

        if row["status"] != "approved" or row["decision"] != "approved":
            raise ProposalNotApprovedError(
                "Both proposal and approval must be approved"
            )

        _validate_action(row)

        existing = conn.execute(
            "SELECT execution_id, status FROM execution_records WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()
        if existing is not None:
            raise ExecutionConflictError(
                f"Proposal already claimed with status {existing['status']}"
            )

        execution_id = str(uuid4())
        claimed_at = datetime.now(timezone.utc).isoformat()

        conn.execute(
            """
            INSERT INTO execution_records (
                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at
            ) VALUES (?, ?, ?, ?, ?, ?, 'claimed', ?)
            """,
            (
                execution_id,
                proposal_id,
                executor_id,
                row["action_type"],
                row["target_ip"],
                row["ttl_seconds"],
                claimed_at,
            ),
        )
        _audit(conn, executor_id, "execution_claimed", execution_id)
        conn.commit()

        return {
            "execution_id": execution_id,
            "proposal_id": proposal_id,
            "executor_id": executor_id,
            "action_type": row["action_type"],
            "status": "claimed",
            "claimed_at": claimed_at,
        }

    except (ProposalNotApprovedError, ExecutionConflictError,
            ExecutionIntegrityError, ValueError):
        conn.rollback()
        raise
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        raise ExecutionConflictError("Execution claim conflicts with existing state") from exc
    except Exception:
        conn.rollback()
        raise


def start_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
) -> dict:
    """Move a claimed record to executing; does not run an action."""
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
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")

        started_at = datetime.now(timezone.utc).isoformat()
        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = 'executing', started_at = ?
            WHERE execution_id = ? AND status = 'claimed'
            """,
            (started_at, execution_id),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError("Execution state changed concurrently")

        _audit(conn, executor_id, "execution_started", execution_id)
        conn.commit()
        return {"execution_id": execution_id, "status": "executing",
                "started_at": started_at}

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise


def finish_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
    succeeded: bool,
) -> dict:
    """Record an executor-reported outcome; does not verify external effects."""
    execution_id = _validate_uuid(execution_id, "execution_id")
    executor_id = _validate_executor(executor_id)
    if not isinstance(succeeded, bool):
        raise ValueError("succeeded must be a boolean")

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
        if row["status"] != "executing":
            raise ExecutionConflictError("Execution is not in executing state")

        status = "succeeded" if succeeded else "failed"
        completed_at = datetime.now(timezone.utc).isoformat()
        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = ?, completed_at = ?
            WHERE execution_id = ? AND status = 'executing'
            """,
            (status, completed_at, execution_id),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError("Execution state changed concurrently")

        _audit(conn, executor_id, f"execution_{status}", execution_id)
        conn.commit()
        return {"execution_id": execution_id, "status": status,
                "completed_at": completed_at}

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise
PY

cat > tests/test_execution_gateway.py <<'PY'
import sqlite3
import unittest
from uuid import uuid4

from app.services.execution_gateway import (
    EXECUTION_SCHEMA,
    ExecutionConflictError,
    ExecutionIntegrityError,
    ProposalNotApprovedError,
    claim_execution,
    finish_execution,
    initialize_execution_schema,
    start_execution,
)


class TestExecutionGateway(unittest.TestCase):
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

    def tearDown(self):
        self.conn.close()

    def add_proposal(
        self,
        status="approved",
        decision="approved",
        action_type="temporary_block_ip",
        target_ip="8.8.8.8",
        ttl_seconds=300,
        requires_human_approval=1,
    ):
        self.conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (self.proposal_id, status, action_type, target_ip,
             ttl_seconds, requires_human_approval),
        )
        self.conn.execute(
            """
            INSERT INTO action_approvals (approval_id, proposal_id, decision)
            VALUES (?, ?, ?)
            """,
            (str(uuid4()), self.proposal_id, decision),
        )
        self.conn.commit()

    def claim(self):
        return claim_execution(self.conn, self.proposal_id, "test-executor")

    def test_claim_requires_both_records_approved(self):
        self.add_proposal(status="pending", decision="approved")
        with self.assertRaises(ProposalNotApprovedError):
            self.claim()
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            0,
        )

    def test_claim_rejects_pending_approval(self):
        self.add_proposal(status="approved", decision="pending")
        with self.assertRaises(ProposalNotApprovedError):
            self.claim()

    def test_claim_creates_one_execution_record_and_audit(self):
        self.add_proposal()
        result = self.claim()
        self.assertEqual(result["status"], "claimed")
        row = self.conn.execute(
            "SELECT * FROM execution_records"
        ).fetchone()
        self.assertEqual(row["proposal_id"], self.proposal_id)
        self.assertEqual(row["target_ip"], "8.8.8.8")
        self.assertEqual(row["ttl_seconds"], 300)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_duplicate_claim_is_rejected(self):
        self.add_proposal()
        self.claim()
        with self.assertRaises(ExecutionConflictError):
            self.claim()
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            1,
        )

    def test_private_target_ip_is_rejected(self):
        self.add_proposal(target_ip="192.168.1.10")
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            0,
        )

    def test_invalid_ttl_is_rejected(self):
        self.add_proposal(ttl_seconds=901)
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

    def test_human_approval_flag_is_mandatory(self):
        self.add_proposal(requires_human_approval=0)
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

    def test_non_block_action_rejects_ip_metadata(self):
        self.add_proposal(
            action_type="notify",
            target_ip="8.8.8.8",
            ttl_seconds=300,
        )
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

    def test_successful_state_transitions(self):
        self.add_proposal()
        claimed = self.claim()
        started = start_execution(
            self.conn, claimed["execution_id"], "test-executor"
        )
        finished = finish_execution(
            self.conn, claimed["execution_id"], "test-executor", True
        )
        self.assertEqual(started["status"], "executing")
        self.assertEqual(finished["status"], "succeeded")
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()["status"],
            "succeeded",
        )
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            3,
        )

    def test_failed_outcome_is_recorded(self):
        self.add_proposal()
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], "test-executor")
        result = finish_execution(
            self.conn, claimed["execution_id"], "test-executor", False
        )
        self.assertEqual(result["status"], "failed")

    def test_cannot_finish_before_start(self):
        self.add_proposal()
        claimed = self.claim()
        with self.assertRaises(ExecutionConflictError):
            finish_execution(
                self.conn, claimed["execution_id"], "test-executor", True
            )

    def test_cannot_start_twice(self):
        self.add_proposal()
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], "test-executor")
        with self.assertRaises(ExecutionConflictError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")

    def test_executor_identity_is_bound_to_claim(self):
        self.add_proposal()
        claimed = self.claim()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(
                self.conn, claimed["execution_id"], "different-executor"
            )

    def test_invalid_uuid_is_rejected(self):
        with self.assertRaises(ValueError):
            claim_execution(self.conn, "not-a-uuid", "test-executor")

    def test_execution_schema_is_idempotent(self):
        initialize_execution_schema(self.conn)
        self.assertIsNotNone(
            self.conn.execute(
                "SELECT name FROM sqlite_master WHERE name='execution_records'"
            ).fetchone()
        )


if __name__ == "__main__":
    unittest.main()
PY

echo "===== 1. SYNTAX CHECK ====="
venv/bin/python -m py_compile \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py
echo "COMPILE_EXIT=$?"

echo
echo "===== 2. TARGETED ISOLATED TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway -v
echo "TEST_EXIT=$?"

echo
echo "===== 3. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py
sha256sum \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
