# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 2: Building the API
# Section: 2.1 The API Module
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && cat > app/api/firewall_authorizations.py <<'PY'
import sqlite3
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.core.api_auth import require_identity
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
    ProposalNotApprovedError,
)
from app.services.firewall_authorization_signer import (
    FirewallAuthorizationSigningError,
    create_authorization_for_approved_proposal,
)

router = APIRouter(
    prefix="/api/v1/firewall-authorizations",
    tags=["Firewall Authorizations"],
)


class FirewallAuthorizationResponse(BaseModel):
    operation_id: UUID
    execution_id: UUID
    status: str
    request_digest: str
    token_expires_at: int


@router.post(
    "/{proposal_id}",
    response_model=FirewallAuthorizationResponse,
)
async def create_firewall_authorization(
    proposal_id: UUID,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    try:
        result = create_authorization_for_approved_proposal(
            proposal_id=str(proposal_id),
            executor_id=identity["token_id"],
            executor_principal_id=identity["principal_id"],
        )
    except (ProposalNotApprovedError, ExecutionConflictError) as exc:
        raise HTTPException(
            status_code=409,
            detail="Proposal is not eligible for a new execution claim",
        ) from exc
    except ExecutionIntegrityError as exc:
        raise HTTPException(
            status_code=500,
            detail="Execution authorization integrity failure",
        ) from exc
    except (sqlite3.Error, OSError, FirewallAuthorizationSigningError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Firewall authorization service unavailable",
        ) from exc

    return FirewallAuthorizationResponse(**result)
PY
