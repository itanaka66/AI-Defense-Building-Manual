# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 3: Checking the Execution Flow on the Shadow DB
# Section: 3.2 Cancellation
# Run on: VM 230
# Script 2 of chapter 3 in this part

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
from app.services.execution_gateway import (
    request_execution_cancel,
    confirm_execution_cancel,
)

assert Path(DB_PATH).resolve() == db_path.resolve()

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row

try:
    row = conn.execute(
        """
        SELECT execution_id, executor_id, status
        FROM execution_records
        WHERE executor_id = 'shadow-mock-executor'
          AND status = 'executing'
        ORDER BY claimed_at DESC
        LIMIT 1
        """
    ).fetchone()

    assert row is not None, "TEST_EXECUTION_NOT_FOUND"
    execution_id = row["execution_id"]
    executor_id = row["executor_id"]

    requested = request_execution_cancel(
        conn, execution_id, executor_id
    )
    assert requested["status"] == "cancel_requested", requested

    confirmed = confirm_execution_cancel(
        conn, execution_id, executor_id
    )
    assert confirmed["status"] == "cancelled", confirmed

    final = conn.execute(
        "SELECT status FROM execution_records WHERE execution_id = ?",
        (execution_id,),
    ).fetchone()

    assert final["status"] == "cancelled"

    print("EXECUTING_TO_CANCEL_REQUESTED: PASS")
    print("CANCEL_CONFIRMATION: PASS")
    print("FINAL_STATUS:", final["status"])

except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY
