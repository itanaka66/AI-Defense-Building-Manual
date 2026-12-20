# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 3: Recovery and Expiry
# Section: 3.2 expire_stale_executions()
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix transaction ownership in expire_stale_executions
# Changes: only the shadow's app/services/execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_gateway.py \
  /var/tmp/execution_gateway.py.before_timeout_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

func_start = source.index("def expire_stale_executions(")
start = source.index('    try:\n        conn.execute("BEGIN IMMEDIATE")\n', func_start)
end_marker = '''    except Exception:
        conn.rollback()
        raise
'''
end = source.index(end_marker, start) + len(end_marker)

old = source[start:end]

new = '''    owns_transaction = not conn.in_transaction
    savepoint = "expire_stale_executions_sp"

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")
        else:
            conn.execute(f"SAVEPOINT {savepoint}")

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

        if owns_transaction:
            conn.commit()
        else:
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")

        return transitions

    except Exception:
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise
'''

if not old.startswith('    try:\n        conn.execute("BEGIN IMMEDIATE")'):
    raise SystemExit("TIMEOUT_FUNCTION_BODY_UNEXPECTED")
if source.count(old) != 1:
    raise SystemExit("TIMEOUT_FUNCTION_BODY_MATCH_NOT_UNIQUE")

path.write_text(source.replace(old, new, 1))
print("TIMEOUT_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionTimeoutRecovery \
  -v
