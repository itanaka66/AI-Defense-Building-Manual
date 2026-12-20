# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 2: The Verification Service
# Section: 2.2 Fixing the Commit
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow source only
# Purpose: commit the transaction when the verification service ends normally
# Changes: shadow Python source only. Production is not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/services/execution_verification_service.py \
  app/services/execution_verification_service.py.pre-commit-fix

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification_service.py")
source = path.read_text()

old = '''        return {
            "verification_id": verification_id,
            "execution_id": execution_id,
            "verifier_id": verifier_id,
            "result": result,
            "evidence_type": evidence_type,
            "verified_at": verified_at,
        }
'''

new = '''        conn.commit()

        return {
            "verification_id": verification_id,
            "execution_id": execution_id,
            "verifier_id": verifier_id,
            "result": result,
            "evidence_type": evidence_type,
            "verified_at": verified_at,
        }
'''

if source.count(old) != 1:
    raise SystemExit("ABORT: expected return block not found exactly once")

path.write_text(source.replace(old, new, 1))
print("COMMIT_FIX_APPLIED")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification_service.py

echo
echo "===== COMMIT LOCATION ====="
grep -n -B4 -A10 'conn.commit()' \
  app/services/execution_verification_service.py
