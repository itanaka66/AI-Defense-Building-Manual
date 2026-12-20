# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 1: Cancellation
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: add executor principal matching for cancellation requests and confirmations
# Changes: shadow source only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

def update_function(source, name):
    start = source.index(f"def {name}(")
    end = source.find("\ndef ", start + 5)
    if end < 0:
        end = len(source)
    section = source[start:end]

    old_signature = '''    executor_id: str,
) -> dict:
'''
    new_signature = '''    executor_id: str,
    executor_principal_id: str | None = None,
) -> dict:
'''
    old_select = '''            SELECT executor_id, status
            FROM execution_records
'''
    new_select = '''            SELECT executor_id, executor_principal_id, status
            FROM execution_records
'''
    old_check = '''        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
'''

    new_check = old_check + '''        if row["executor_principal_id"] is not None:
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
'''

    for old, label in (
        (old_signature, "signature"),
        (old_select, "select"),
        (old_check, "identity check"),
    ):
        if section.count(old) != 1:
            raise SystemExit(f"{name}: {label} not unique")

    section = section.replace(old_signature, new_signature, 1)
    section = section.replace(old_select, new_select, 1)
    section = section.replace(old_check, new_check, 1)
    return source[:start] + section + source[end:]

for function_name in (
    "request_execution_cancel",
    "confirm_execution_cancel",
):
    text = update_function(text, function_name)

path.write_text(text)
print("CANCEL_EXECUTOR_PRINCIPAL_CHECKS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py
