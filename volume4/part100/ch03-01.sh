# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 3: Checking the Execution Flow on the Shadow DB
# Section: 3.1 From Approval to Starting Execution and Mock Execution
# Run on: VM 230
# Script 1 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path
from uuid import uuid4
from datetime import datetime, timezone

shadow = Path("/var/tmp/ai-defense-manager-shadow")
db_path = shadow / "data/ai-defense-shadow.db"
os.chdir(shadow)

from app.services.analysis_history import DB_PATH
from app.services.execution_gateway import claim_execution, start_execution
from app.services.mock_execution_adapter import simulate_action

assert Path(DB_PATH).resolve() == db_path.resolve()

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")

proposal_id = str(uuid4())
run_id = str(uuid4())
request_id = str(uuid4())
approval_id = str(uuid4())
now = datetime.now(timezone.utc).isoformat()

try:
    conn.execute("BEGIN IMMEDIATE")

    conn.execute(
        """
        INSERT INTO analysis_runs (
            run_id, request_id, created_at, severity, confidence,
            summary, recommended_action, reasoning, evidence_count, status
        ) VALUES (?, ?, ?, 'high', 0.95, ?, 'notify', ?, 0, 'completed')
        """,
        (run_id, request_id, now, "Synthetic shadow integration test",
         "Test-only reasoning; no external action."),
    )

    conn.execute(
        """
        INSERT INTO action_proposals (
            proposal_id, run_id, action_type, target_ip, ttl_seconds,
            requires_human_approval, status, created_at
        ) VALUES (?, ?, 'notify', NULL, NULL, 1, 'approved', ?)
        """,
        (proposal_id, run_id, now),
    )

    conn.execute(
        """
        INSERT INTO action_approvals (
            approval_id, proposal_id, decision, decided_by, decided_at
        ) VALUES (?, ?, 'approved', 'shadow-test-operator', ?)
        """,
        (approval_id, proposal_id, now),
    )

    conn.commit()

    claimed = claim_execution(conn, proposal_id, "shadow-mock-executor")
    started = start_execution(
        conn, claimed["execution_id"], "shadow-mock-executor"
    )
    result = simulate_action(claimed["action_type"])

    row = conn.execute(
        "SELECT status FROM execution_records WHERE execution_id = ?",
        (claimed["execution_id"],),
    ).fetchone()

    assert claimed["status"] == "claimed", claimed
    assert started["status"] == "executing", started
    assert result["outcome"] == "simulated", result
    assert result["simulated"] is True
    assert result["external_action_performed"] is False
    assert row["status"] == "executing", dict(row)

    print("SHADOW_DATABASE_PATH_ASSERTION: PASS")
    print("APPROVED_PROPOSAL_CLAIM: PASS")
    print("EXECUTION_START: PASS")
    print("MOCK_ADAPTER_RESULT: PASS")
    print("SIMULATION_NOT_RECORDED_AS_SUCCESS: PASS")
    print("EXECUTION_DB_STATUS:", row["status"])

except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY
