# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 3: Checking the Execution Flow on the Shadow DB
# Section: 3.3 Expiry
# Run on: VM 230
# Script 4 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path
from datetime import datetime, timezone

shadow = Path("/var/tmp/ai-defense-manager-shadow")
db_path = shadow / "data/ai-defense-shadow.db"
os.chdir(shadow)

from app.services.analysis_history import DB_PATH
from app.services.execution_gateway import expire_stale_executions

assert Path(DB_PATH).resolve() == db_path.resolve()

target_id = "ca7c819c-5e91-4f63-8859-755c701702b6"
conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row

try:
    active = conn.execute("""
        SELECT execution_id, status
        FROM execution_records
        WHERE status IN ('claimed', 'executing', 'cancel_requested')
    """).fetchall()

    assert len(active) == 1, [dict(r) for r in active]
    assert active[0]["execution_id"] == target_id
    assert active[0]["status"] == "executing"

    now = datetime(2026, 11, 27, 23, 51, tzinfo=timezone.utc)

    result = expire_stale_executions(
        conn,
        claimed_timeout_seconds=60,
        executing_timeout_seconds=60,
        now=now,
    )

    row = conn.execute("""
        SELECT status, completed_at
        FROM execution_records
        WHERE execution_id = ?
    """, (target_id,)).fetchone()

    assert row is not None
    assert row["status"] == "recovery_required", dict(row)
    assert target_id in result["recovery_required"]
    assert not result["timed_out"]

    print("TIMEOUT_DETECTION: PASS")
    print("EXECUTING_TO_RECOVERY_REQUIRED: PASS")
    print("NO_AUTOMATIC_SUCCESS_OR_FAILURE: PASS")
    print("TRANSITIONS:", result)
    print("FINAL_STATUS:", row["status"])

finally:
    conn.close()
PY
