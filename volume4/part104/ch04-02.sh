# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 4: Saving the Principal ID in Verification Records
# Section: 4.2 The Service
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution_verification_service.py only
# Purpose: save verifier_principal_id in verification records
# Changes: 1 shadow source file. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/services/execution_verification_service.py \
  app/services/execution_verification_service.py.pre-verifier-principal

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification_service.py")
source = path.read_text()

old = '''    evidence_sha256: str | None = None,
) -> dict:
'''
new = '''    evidence_sha256: str | None = None,
    verifier_principal_id: str | None = None,
) -> dict:
'''
if source.count(old) != 1:
    raise SystemExit("FUNCTION_SIGNATURE_NOT_UNIQUE")
source = source.replace(old, new, 1)

old = '''    verifier_id = _validate_identifier(verifier_id, "verifier_id")

    if result not in _ALLOWED_RESULTS:
'''
new = '''    verifier_id = _validate_identifier(verifier_id, "verifier_id")
    verifier_principal_id = _validate_identifier(
        verifier_principal_id, "verifier_principal_id"
    )

    if result not in _ALLOWED_RESULTS:
'''
if source.count(old) != 1:
    raise SystemExit("IDENTIFIER_VALIDATION_POINT_NOT_UNIQUE")
source = source.replace(old, new, 1)

old = '''                verification_id, execution_id, verifier_id, result,
                evidence_type, evidence_ref, evidence_sha256,
                reason, verified_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
'''
new = '''                verification_id, execution_id, verifier_id,
                verifier_principal_id, result, evidence_type,
                evidence_ref, evidence_sha256, reason, verified_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
'''
if source.count(old) != 1:
    raise SystemExit("INSERT_COLUMNS_NOT_UNIQUE")
source = source.replace(old, new, 1)

old = '''                execution_id,
                verifier_id,
                result,
                evidence_type,
'''
new = '''                execution_id,
                verifier_id,
                verifier_principal_id,
                result,
                evidence_type,
'''
if source.count(old) != 1:
    raise SystemExit("INSERT_VALUES_NOT_UNIQUE")
source = source.replace(old, new, 1)

path.write_text(source)
print("VERIFICATION_SERVICE_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification_service.py

echo "SERVICE_SYNTAX=PASS"
