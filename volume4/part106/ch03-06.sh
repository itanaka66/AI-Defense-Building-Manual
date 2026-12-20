# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.3 Checking It at start and finish
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: verify at start that it matches the saved executor principal
# Changes: shadow source only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

old_signature = '''def start_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
) -> dict:
'''
new_signature = '''def start_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
    executor_principal_id: str | None = None,
) -> dict:
'''

old_select = '''                e.executor_id, e.status, e.proposal_id,
                e.action_type, e.target_ip, e.ttl_seconds,
'''
new_select = '''                e.executor_id, e.executor_principal_id,
                e.status, e.proposal_id,
                e.action_type, e.target_ip, e.ttl_seconds,
'''

old_check = '''        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
'''
new_check = '''        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["executor_principal_id"] is not None:
            if executor_principal_id is None:
                raise ExecutionIntegrityError(
                    "Authenticated executor principal is required"
                )
            executor_principal_id = _validate_executor_principal(
                executor_principal_id
            )
            if row["executor_principal_id"] != executor_principal_id:
                raise ExecutionIntegrityError(
                    "Executor principal identity mismatch"
                )
        elif executor_principal_id is not None:
            raise ExecutionIntegrityError(
                "Execution has no authenticated executor principal"
            )
        if row["status"] != "claimed":
'''

for old, label in (
    (old_signature, "START_SIGNATURE"),
    (old_select, "START_SELECT"),
    (old_check, "START_IDENTITY_CHECK"),
):
    if text.count(old) != 1:
        raise SystemExit(f"{label}_NOT_UNIQUE")

text = text.replace(old_signature, new_signature, 1)
text = text.replace(old_select, new_select, 1)
text = text.replace(old_check, new_check, 1)

path.write_text(text)
print("START_EXECUTOR_PRINCIPAL_CHECK_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py
