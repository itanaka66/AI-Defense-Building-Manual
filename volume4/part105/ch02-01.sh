# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 105 — Chapter 2: Judging Independence by Principal ID
# Section: 2.1 The Service
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_verification_service.py only
# Purpose: judge independence of verifier and executor by principal_id
# Changes: 1 shadow source file. A backup is created before changes. No production changes

set -e
cd /var/tmp/ai-defense-manager-shadow

FILE="app/services/execution_verification_service.py"
cp -a "$FILE" "$FILE.bak-principal-independence"

 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification_service.py")
source = path.read_text()

old = '''        if verifier_id == row["executor_id"]:
            raise ExecutionIntegrityError(
                "Executor cannot verify their own execution"
            )
'''
new = '''        if verifier_principal_id == row["executor_id"]:
            raise ExecutionIntegrityError(
                "Executor principal cannot verify their own execution"
            )
'''

if source.count(old) != 1:
    raise SystemExit("INDEPENDENCE_CHECK_MATCH_COUNT_INVALID")

path.write_text(source.replace(old, new))
print("VERIFIER_PRINCIPAL_INDEPENDENCE_CHECK_UPDATED")
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile "$FILE"

echo "===== UPDATED INDEPENDENCE CHECK ====="
grep -n -B3 -A5 'verifier_principal_id == row' "$FILE"
