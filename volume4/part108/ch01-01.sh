# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 1: Recovery
# Section: 1.1 The Service
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: change recovery processing to judge independence by the authenticated principal
# Changes: shadow service source only. Production is not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

old = '''def resolve_execution_recovery(
    conn: sqlite3.Connection,
    execution_id: str,
    recovery_actor: str,
    resolution: str,
    reason: str,
    external_state_confirmed: bool,
) -> dict:'''

new = '''def resolve_execution_recovery(
    conn: sqlite3.Connection,
    execution_id: str,
    recovery_actor: str,
    resolution: str,
    reason: str,
    external_state_confirmed: bool,
    recovery_principal_id: str | None = None,
) -> dict:'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''    execution_id = _validate_uuid(execution_id, "execution_id")
    recovery_actor = _validate_executor(recovery_actor)

    if resolution not in ("succeeded", "failed", "cancelled"):'''

new = '''    execution_id = _validate_uuid(execution_id, "execution_id")
    recovery_actor = _validate_executor(recovery_actor)
    if recovery_principal_id is None:
        raise ExecutionIntegrityError(
            "Authenticated recovery principal is required"
        )
    recovery_principal_id = _validate_executor_principal(
        recovery_principal_id
    )

    if resolution not in ("succeeded", "failed", "cancelled"):'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?'''

new = '''            SELECT executor_principal_id, status
            FROM execution_records
            WHERE execution_id = ?'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''        if row["executor_id"] == recovery_actor:
            raise ExecutionIntegrityError(
                "Recovery must be performed by a different operator"
            )'''

new = '''        if row["executor_principal_id"] is None:
            raise ExecutionIntegrityError(
                "Execution has no authenticated executor principal"
            )
        if row["executor_principal_id"] == recovery_principal_id:
            raise ExecutionIntegrityError(
                "Recovery must be performed by a different operator"
            )'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''def resolve_execution_recovery_from_database(
    execution_id: str,
    recovery_actor: str,
    resolution: str,
    reason: str,
    external_state_confirmed: bool,
) -> dict:'''

new = '''def resolve_execution_recovery_from_database(
    execution_id: str,
    recovery_actor: str,
    resolution: str,
    reason: str,
    external_state_confirmed: bool,
    recovery_principal_id: str | None = None,
) -> dict:'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''            recovery_actor,
            resolution,
            reason,
            external_state_confirmed,
        )


def expire_stale_executions'''

new = '''            recovery_actor,
            resolution,
            reason,
            external_state_confirmed,
            recovery_principal_id,
        )


def expire_stale_executions'''

assert source.count(old) == 1
source = source.replace(old, new)

path.write_text(source)
print("RECOVERY_SERVICE_PRINCIPAL_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/services/execution_gateway.py
