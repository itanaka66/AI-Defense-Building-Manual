# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 1: Building the API
# Section: 1.1 The Router File
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a router dedicated to the dry-run API in the shadow environment
# Changes: shadow only (new file created)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > app/api/dry_runs.py <<'PY'
import sqlite3
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.core.api_auth import require_identity
from app.services import analysis_history
from app.services.dry_run_service import simulate_approved_proposal
from app.services.execution_gateway import (
    ExecutionIntegrityError,
    ProposalNotApprovedError,
)


router = APIRouter(
    prefix="/api/v1/executions",
    tags=["Execution Dry Runs"],
)


class DryRunResponse(BaseModel):
    proposal_id: UUID
    outcome: str
    simulated: bool
    action_type: str
    external_action_performed: bool
    approval_checked: bool
    persistent_state_changed: bool


@router.post(
    "/proposals/{proposal_id}/dry-run",
    response_model=DryRunResponse,
)
def dry_run_approved_proposal(
    proposal_id: UUID,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    try:
        with analysis_history._connection() as conn:
            result = simulate_approved_proposal(
                conn,
                str(proposal_id),
            )
    except ProposalNotApprovedError as exc:
        if str(exc) == "Proposal or approval record not found":
            raise HTTPException(
                status_code=404,
                detail="Proposal or approval record not found",
            ) from exc
        raise HTTPException(
            status_code=409,
            detail="Proposal is not approved for simulation",
        ) from exc
    except ExecutionIntegrityError as exc:
        raise HTTPException(
            status_code=422,
            detail="Invalid dry-run proposal",
        ) from exc
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Dry-run service unavailable",
        ) from exc

    return DryRunResponse(**result)
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/dry_runs.py
