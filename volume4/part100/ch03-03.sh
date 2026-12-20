# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 3: Checking the Execution Flow on the Shadow DB
# Section: 3.3 Expiry
# Run on: VM 230
# Script 3 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = Path("/var/tmp/ai-defense-manager-shadow")
db_path = shadow / "data/ai-defense-shadow.db"
os.chdir(shadow)

from app.services.analysis_history import DB_PATH
from app.services.execution_gateway import expire_stale_executions

assert Path(DB_PATH).resolve() == db_path.resolve()

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")

now = datetime.now(timezone.utc)
old_time = (now - timedelta(hours=2)).isoformat()
proposal_id = str(uuid4())
run_id = str(uuid4())
request_id = str(uuid4())
approval_id = str(uuid4())
execution_id = str(uuid4())

try:
    conn.execute("BEGIN IMMEDIATE")

    conn.execute(
        """
        INSERT INTO analysis_runs (
            run_id, request_id, created_at, severity, confidence,
            summary, recommended_action, reasoning, evidence_count, status
        ) VALUES (?, ?, ?, 'high', 0.95, ?, 'notify', ?, 0, 'completed')
        """,
        (run_id, request_id, old_time, "Synthetic timeout test",
         "Test-only reasoning."),
    )

    conn.execute(
        """
        INSERT INTO action_proposals (
            proposal_id, run_id, action_type, target_ip, ttl_seconds,
            requires_human_approval, status, created_at
        ) VALUES (?, ?, 'notify', NULL, NULL, 1, 'approved', ?)
        """,
        (proposal_id, run_id, old_time),
    )

    conn.execute(
        """
        INSERT INTO action_approvals (
            approval_id, proposal_id, decision, decided_by, decided_at
        ) VALUES (?, ?, 'approved', 'shadow-timeout-operator', ?)
        """,
        (approval_id, proposal_id, old_time),
    )

    conn.execute(
        """
        INSERT INTO execution_records (
            execution_id, proposal_id, executor_id, action_type,
            target_ip, ttl_seconds, status, claimed_at, started_at
        ) VALUES (?, ?, 'shadow-timeout-executor', 'notify',
                  NULL, NULL, 'executing', ?, ?)
        """,
        (execution_id, proposal_id, old_time, old_time),
    )

    conn.commit()

    expired = expire_stale_executions(
        conn,
        now=now,
        timeout_seconds=60,
    )

    final = conn.execute(
        "SELECT status FROM execution_records WHERE execution_id = ?",
        (execution_id,),
    ).fetchone()

    assert final is not None
    assert final["status"] == "recovery_required", dict(final)

    print("STALE_EXECUTION_DETECTED: PASS")
    print("EXECUTING_TO_RECOVERY_REQUIRED: PASS")
    print("NO_AUTOMATIC_SUCCESS_OR_FAILURE: PASS")
    print("FINAL_STATUS:", final["status"])
    print("EXPIRE_RESULT_TYPE:", type(expired).__name__)

except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY
