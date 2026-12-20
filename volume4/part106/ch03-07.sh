# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.3 Checking It at start and finish
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: verify at finish that it matches the saved executor principal
# Changes: shadow source only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

old_signature = '''def finish_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
    succeeded: bool,
) -> dict:
'''
new_signature = '''def finish_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
    succeeded: bool,
    executor_principal_id: str | None = None,
) -> dict:
'''

old_select = '''            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
'''
new_select = '''            SELECT executor_id, executor_principal_id, status
            FROM execution_records
            WHERE execution_id = ?
'''

old_check = '''        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "executing":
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
        if row["status"] != "executing":
'''

if text.count(old_signature) != 1:
    raise SystemExit("FINISH_SIGNATURE_NOT_UNIQUE")

# Target only the SELECT statement inside the finish function
start = text.index(old_signature)
end = text.index("\ndef request_execution_cancel(", start)
section = text[start:end]

if section.count(old_select) != 1:
    raise SystemExit("FINISH_SELECT_NOT_UNIQUE")
if section.count(old_check) != 1:
    raise SystemExit("FINISH_IDENTITY_CHECK_NOT_UNIQUE")

section = section.replace(old_signature, new_signature, 1)
section = section.replace(old_select, new_select, 1)
section = section.replace(old_check, new_check, 1)
text = text[:start] + section + text[end:]

path.write_text(text)
print("FINISH_EXECUTOR_PRINCIPAL_CHECK_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py
