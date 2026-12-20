# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 1: Recovery
# Section: 1.2 The API
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/api/recovery.py
# Purpose: unify the recovery API on the common authentication dependency
# Changes: shadow API source only. Production is not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/api/recovery.py")
source = path.read_text()

source = source.replace(
    "import sqlite3\nimport re\n",
    "import sqlite3\n",
)
source = source.replace(
    "from fastapi import APIRouter, Depends, Header, HTTPException",
    "from fastapi import APIRouter, Depends, HTTPException",
)
source = source.replace(
    "from app.core.api_auth import require_scope",
    "from app.core.api_auth import require_identity",
)

start = source.index("def _actor(")
end = source.index("@router.post(", start)
source = source[:start] + source[end:]

source = source.replace(
    '    dependencies=[Depends(require_scope("recovery"))],\n',
    "",
)

old = '''async def resolve_recovery(
    execution_id: UUID,
    request: RecoveryResolutionRequest,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    actor = _actor(authorization)
'''

new = '''async def resolve_recovery(
    execution_id: UUID,
    request: RecoveryResolutionRequest,
    recovery_identity: dict[str, str] = Depends(require_identity("recovery")),
):
    actor = recovery_identity["token_id"]
    recovery_principal_id = recovery_identity["principal_id"]
'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''            request.reason,
            request.external_state_confirmed,
        )'''

new = '''            request.reason,
            request.external_state_confirmed,
            recovery_principal_id,
        )'''

assert source.count(old) == 1
source = source.replace(old, new)

old = '''        if message == "Recovery must be performed by a different operator":
            raise HTTPException(
                status_code=403,
                detail="Recovery requires a different operator",
            ) from exc'''

new = '''        if message in {
            "Recovery must be performed by a different operator",
            "Execution has no authenticated executor principal",
            "Authenticated recovery principal is required",
        }:
            raise HTTPException(
                status_code=403,
                detail="Recovery requires an independently authenticated operator",
            ) from exc'''

assert source.count(old) == 1
source = source.replace(old, new)

path.write_text(source)
print("RECOVERY_API_IDENTITY_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/recovery.py
