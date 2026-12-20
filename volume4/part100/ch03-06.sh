# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 3: Checking the Execution Flow on the Shadow DB
# Section: 3.5 Invalid Recovery Requests
# Run on: VM 230
# Script 6 of chapter 3 in this part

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

conn = sqlite3.connect(str(db_path))
conn.row_factory = sqlite3.Row

cases = [
    (
        "SAME_EXECUTOR_REJECTED",
        "shadow-timeout-executor",
        "failed",
        "valid reason",
        True,
    ),
    (
        "UNCONFIRMED_EXTERNAL_STATE_REJECTED",
        "shadow-another-operator",
        "failed",
        "valid reason",
        False,
    ),
    (
        "UNSUPPORTED_RESOLUTION_REJECTED",
        "shadow-another-operator",
        "unknown",
        "valid reason",
        True,
    ),
    (
        "EMPTY_REASON_REJECTED",
        "shadow-another-operator",
        "failed",
        "   ",
        True,
    ),
]

try:
    before = conn.execute("""
        SELECT status FROM execution_records
        WHERE execution_id = ?
    """, (execution_id,)).fetchone()
    assert before["status"] == "failed"

    audit_before = conn.execute(
        "SELECT COUNT(*) FROM audit_logs WHERE target_id = ?",
        (execution_id,),
    ).fetchone()[0]

    for label, actor, resolution, reason, confirmed in cases:
        try:
            resolve_execution_recovery(
                conn,
                execution_id,
                actor,
                resolution,
                reason,
                confirmed,
            )
        except (ValueError, Exception) as exc:
            print(label + ": PASS (" + type(exc).__name__ + ")")
        else:
            raise AssertionError(label + ": request unexpectedly accepted")

        current = conn.execute("""
            SELECT status FROM execution_records
            WHERE execution_id = ?
        """, (execution_id,)).fetchone()
        assert current["status"] == "failed"

    audit_after = conn.execute(
        "SELECT COUNT(*) FROM audit_logs WHERE target_id = ?",
        (execution_id,),
    ).fetchone()[0]

    assert audit_after == audit_before
    print("NO_DATABASE_STATE_CHANGE: PASS")
    print("NO_EXTRA_AUDIT_RECORDS: PASS")

finally:
    conn.close()
PY
