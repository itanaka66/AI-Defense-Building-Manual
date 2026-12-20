# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 3: Recovery and Expiry
# Section: 3.1 resolve_execution_recovery()
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix transaction ownership in resolve_execution_recovery
# Changes: only the shadow's app/services/execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_gateway.py \
  /var/tmp/execution_gateway.py.before_recovery_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

start = source.index("    try:\n        conn.execute(\"BEGIN IMMEDIATE\")\n", source.index("def resolve_execution_recovery("))
end_marker = '''    except Exception:
        conn.rollback()
        raise
'''
end = source.index(end_marker, start) + len(end_marker)

old = source[start:end]

new = '''    owns_transaction = not conn.in_transaction
    savepoint = "resolve_execution_recovery_sp"

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")
        else:
            conn.execute(f"SAVEPOINT {savepoint}")

        row = conn.execute(
            """
            SELECT executor_principal_id, status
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
        if row["executor_principal_id"] is None:
            raise ExecutionIntegrityError(
                "Execution has no authenticated executor principal"
            )
        if row["executor_principal_id"] == recovery_principal_id:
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

        if owns_transaction:
            conn.commit()
        else:
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")

        return {
            "execution_id": execution_id,
            "status": resolution,
            "recovery_actor": recovery_actor,
            "completed_at": completed_at,
        }

    except Exception:
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise
'''

if not old.startswith('    try:\n        conn.execute("BEGIN IMMEDIATE")'):
    raise SystemExit("UNEXPECTED_FUNCTION_BODY")
if source.count(old) != 1:
    raise SystemExit("RECOVERY_BODY_MATCH_NOT_UNIQUE")

path.write_text(source.replace(old, new, 1))
print("RECOVERY_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionRecoveryResolution \
  -v
