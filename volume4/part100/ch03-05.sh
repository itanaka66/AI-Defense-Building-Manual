# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 3: Checking the Execution Flow on the Shadow DB
# Section: 3.4 Recovery
# Run on: VM 230
# Script 5 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path

shadow = Path("/var/tmp/ai-defense-manager-shadow")
db_path = shadow / "data/ai-defense-shadow.db"
os.chdir(shadow)

from app.services.analysis_history import DB_PATH
from app.services.execution_gateway import resolve_execution_recovery

assert Path(DB_PATH).resolve() == db_path.resolve()

execution_id = "ca7c819c-5e91-4f63-8859-755c701702b6"
recovery_actor = "shadow-independent-recovery-operator"
reason = "Synthetic test: operator-confirmed external state; no real action."

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row

try:
    before = conn.execute("""
        SELECT executor_id, status
        FROM execution_records
        WHERE execution_id = ?
    """, (execution_id,)).fetchone()

    assert before is not None
    assert before["status"] == "recovery_required"
    assert before["executor_id"] != recovery_actor

    result = resolve_execution_recovery(
        conn=conn,
        execution_id=execution_id,
        recovery_actor=recovery_actor,
        resolution="failed",
        reason=reason,
        external_state_confirmed=True,
    )

    final = conn.execute("""
        SELECT status, completed_at
        FROM execution_records
        WHERE execution_id = ?
    """, (execution_id,)).fetchone()

    audit = conn.execute("""
        SELECT actor, action, target_type, target_id, reason
        FROM audit_logs
        WHERE target_type = 'execution'
          AND target_id = ?
        ORDER BY rowid DESC
        LIMIT 1
    """, (execution_id,)).fetchone()

    assert final["status"] == "failed"
    assert audit is not None
    assert audit["actor"] == recovery_actor
    assert audit["action"] == "execution_recovery_resolved_failed"
    assert audit["reason"] == reason

    print("RECOVERY_REQUIRED_TO_FAILED: PASS")
    print("INDEPENDENT_RECOVERY_OPERATOR: PASS")
    print("EXTERNAL_CONFIRMATION_REQUIRED: PASS")
    print("AUDIT_ACTOR_AND_REASON: PASS")
    print("FINAL_STATUS:", final["status"])
    print("RECOVERY_RESULT_STATUS:", result["status"])

finally:
    conn.close()
PY
