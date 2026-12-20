# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 2: The Verification API
# Section: 2.1 The API and Sanitization
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow source only
# Purpose: add the independent verification API and sanitize the reason and evidence reference
# Changes: 3 shadow source files

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

# 1. Verification service: sanitize stored text and remove unused import.
service_path = Path("app/services/execution_verification_service.py")
service = service_path.read_text()

if "from app.services.event_sanitizer import sanitize_analysis_text" not in service:
    service = service.replace(
        "import hashlib\n",
        "",
        1,
    )
    service = service.replace(
        "from app.services.execution_gateway import (",
        "from app.services.event_sanitizer import sanitize_analysis_text\n"
        "from app.services.execution_gateway import (",
        1,
    )

old_reason = '''    if not isinstance(reason, str) or not reason.strip() or len(reason) > 1000:
        raise ExecutionIntegrityError("reason must contain 1..1000 characters")
'''
new_reason = '''    if not isinstance(reason, str) or not reason.strip() or len(reason) > 1000:
        raise ExecutionIntegrityError("reason must contain 1..1000 characters")
    reason = sanitize_analysis_text(reason.strip(), 1000)
'''
if old_reason in service:
    service = service.replace(old_reason, new_reason, 1)
elif new_reason not in service:
    raise SystemExit("ABORT: reason validation block not found")

old_ref = '''        evidence_ref = evidence_ref.strip()
        if len(evidence_ref) > 2048:
            raise ExecutionIntegrityError("evidence_ref is too long")
'''
new_ref = '''        evidence_ref = evidence_ref.strip()
        if len(evidence_ref) > 2048:
            raise ExecutionIntegrityError("evidence_ref is too long")
        evidence_ref = sanitize_analysis_text(evidence_ref, 2048)
'''
if old_ref in service:
    service = service.replace(old_ref, new_ref, 1)
elif new_ref not in service:
    raise SystemExit("ABORT: evidence_ref validation block not found")

service_path.write_text(service)

# 2. Dedicated verification API.
api_path = Path("app/api/execution_verifications.py")
if api_path.exists():
    raise SystemExit("ABORT: execution_verifications.py already exists")

api_path.write_text('''import sqlite3
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, ConfigDict, Field, StrictStr

from app.core.api_auth import require_verifier
from app.services import analysis_history
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
)
from app.services.execution_verification_service import (
    record_execution_verification,
)


router = APIRouter(
    prefix="/api/v1/execution-verifications",
    tags=["Execution Verifications"],
)


class ExecutionVerificationRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    result: Literal["verified", "failed", "inconclusive"]
    evidence_type: Literal[
        "external_api",
        "firewall_state",
        "system_log",
        "mock_evidence",
        "manual",
    ]
    reason: StrictStr = Field(min_length=1, max_length=1000)
    evidence_ref: StrictStr | None = Field(default=None, max_length=2048)
    evidence_sha256: StrictStr | None = Field(
        default=None,
        pattern=r"^[0-9a-fA-F]{64}$",
    )


class ExecutionVerificationResponse(BaseModel):
    verification_id: UUID
    execution_id: UUID
    verifier_id: str
    result: str
    evidence_type: str
    verified_at: str


@router.post(
    "/{execution_id}",
    response_model=ExecutionVerificationResponse,
)
async def create_execution_verification(
    execution_id: UUID,
    request: ExecutionVerificationRequest,
    verifier_id: str = Depends(require_verifier()),
):
    try:
        with analysis_history._connection() as conn:
            result = record_execution_verification(
                conn=conn,
                execution_id=str(execution_id),
                verifier_id=verifier_id,
                result=request.result,
                evidence_type=request.evidence_type,
                reason=request.reason,
                evidence_ref=request.evidence_ref,
                evidence_sha256=request.evidence_sha256,
            )
    except ExecutionConflictError as exc:
        raise HTTPException(
            status_code=409,
            detail="Execution verification conflicts with current state",
        ) from exc
    except ExecutionIntegrityError as exc:
        message = str(exc)
        if message == "Execution record not found":
            raise HTTPException(
                status_code=404,
                detail="Execution record not found",
            ) from exc
        if message == "Executor cannot verify their own execution":
            raise HTTPException(
                status_code=403,
                detail="Independent verifier required",
            ) from exc
        raise HTTPException(
            status_code=422,
            detail="Invalid execution verification",
        ) from exc
    except (sqlite3.Error, OSError):
        raise HTTPException(
            status_code=503,
            detail="Execution verification service unavailable",
        )

    return ExecutionVerificationResponse(**result)
''')

# 3. Register router without changing existing routers.
main_path = Path("app/main.py")
main = main_path.read_text()

if "from app.api.execution_verifications import router as execution_verifications_router" not in main:
    anchor = "from app.api.recovery import router as recovery_router\n"
    if anchor not in main:
        raise SystemExit("ABORT: main.py import anchor not found")
    main = main.replace(
        anchor,
        anchor + "from app.api.execution_verifications import router as execution_verifications_router\n",
        1,
    )

if "app.include_router(execution_verifications_router)" not in main:
    anchor = "app.include_router(recovery_router)\n"
    if anchor not in main:
        raise SystemExit("ABORT: main.py router anchor not found")
    main = main.replace(
        anchor,
        anchor + "app.include_router(execution_verifications_router)\n",
        1,
    )

main_path.write_text(main)

print("SERVICE_UPDATED")
print("VERIFICATION_API_CREATED")
print("ROUTER_REGISTERED")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification_service.py \
  app/api/execution_verifications.py \
  app/main.py
echo "SYNTAX_OK"

echo
echo "===== ROUTER IMPORT CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.main import app
routes = [
    (route.path, sorted(route.methods or []))
    for route in app.routes
    if "execution-verifications" in route.path
]
print("VERIFICATION_ROUTES:", routes)
assert any(
    path == "/api/v1/execution-verifications/{execution_id}"
    and "POST" in methods
    for path, methods in routes
)
print("ROUTER_IMPORT_OK")
PY
