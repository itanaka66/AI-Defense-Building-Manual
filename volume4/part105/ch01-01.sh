# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 105 — Chapter 1: Passing the Principal ID to the API
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/api/execution_verifications.py only
# Purpose: pass the authenticated principal_id to the verification service
# Changes: 1 shadow source file. A backup is created before changes. No production changes

set -e
cd /var/tmp/ai-defense-manager-shadow

FILE="app/api/execution_verifications.py"
cp -a "$FILE" "$FILE.bak-principal-identity"

 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/api/execution_verifications.py")
source = path.read_text()

old_import = "from app.core.api_auth import require_verifier"
new_import = "from app.core.api_auth import require_verifier_identity"

old_signature = '    verifier_id: str = Depends(require_verifier()),'
new_signature = '    verifier_identity: dict[str, str] = Depends(require_verifier_identity()),'

old_call = '''                verifier_id=verifier_id,
                result=request.result,'''
new_call = '''                verifier_id=verifier_identity["token_id"],
                verifier_principal_id=verifier_identity["principal_id"],
                result=request.result,'''

if source.count(old_import) != 1:
    raise SystemExit("IMPORT_MATCH_COUNT_INVALID")
if source.count(old_signature) != 1:
    raise SystemExit("DEPENDENCY_MATCH_COUNT_INVALID")
if source.count(old_call) != 1:
    raise SystemExit("SERVICE_CALL_MATCH_COUNT_INVALID")

source = source.replace(old_import, new_import)
source = source.replace(old_signature, new_signature)
source = source.replace(old_call, new_call)

path.write_text(source)
print("SHADOW_VERIFICATION_API_UPDATED")
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile "$FILE"

echo "===== UPDATED API REFERENCES ====="
grep -n -E \
  'api_auth import|verifier_identity|verifier_principal_id|verifier_id=' \
  "$FILE"
