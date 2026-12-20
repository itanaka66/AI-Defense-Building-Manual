# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 3: Judging Verification Independence by the Executor's Principal ID
# Section: 3.2 Fixing the Service
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_verification_service.py
# Purpose: fix the self-verification judgment to be based on the authenticated principal
# Changes: 1 shadow service file only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification_service.py")
source = path.read_text()

old_select = "            SELECT executor_id, status\n"
new_select = "            SELECT executor_principal_id, status\n"

old_check = '''        if verifier_principal_id == row["executor_id"]:
            raise ExecutionIntegrityError(
                "Executor principal cannot verify their own execution"
            )
'''

new_check = '''        if row["executor_principal_id"] is None:
            raise ExecutionIntegrityError(
                "Execution has no authenticated executor principal; "
                "independent verification is unavailable"
            )

        if verifier_principal_id == row["executor_principal_id"]:
            raise ExecutionIntegrityError(
                "Executor principal cannot verify their own execution"
            )
'''

if source.count(old_select) != 1:
    raise SystemExit("SELECT_MARKER_NOT_UNIQUE")
if source.count(old_check) != 1:
    raise SystemExit("PRINCIPAL_CHECK_MARKER_NOT_UNIQUE")

source = source.replace(old_select, new_select, 1)
source = source.replace(old_check, new_check, 1)
path.write_text(source)
print("VERIFICATION_PRINCIPAL_COMPARISON_FIXED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/services/execution_verification_service.py
