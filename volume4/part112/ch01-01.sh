# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 112 — Chapter 1: Building the API
# Section: 1.1 The Router
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create an authentication-required execution API router in the shadow environment
# Changes: 1 new shadow file only. Production source, DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > app/api/executions.py <<'PY'
import sqlite3
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, ConfigDict, StrictBool

from app.core.api_auth import require_identity
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
    ProposalNotApprovedError,
    claim_execution_from_database,
    confirm_execution_cancel_from_database,
    finish_execution_from_database,
    request_execution_cancel_from_database,
    start_execution_from_database,
)


router = APIRouter(
    prefix="/api/v1/executions",
    tags=["Executions"],
)


class ExecutionFinishRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    succeeded: StrictBool


class ExecutionClaimResponse(BaseModel):
    execution_id: UUID
    proposal_id: UUID
    executor_id: str
    action_type: str
    status: str
    claimed_at: str


class ExecutionStateResponse(BaseModel):
    execution_id: UUID
    status: str
    started_at: str | None = None
    completed_at: str | None = None


def _call_gateway(operation, *args, **kwargs):
    try:
        return operation(*args, **kwargs)
    except ProposalNotApprovedError as exc:
        if str(exc) == "Proposal or approval record not found":
            raise HTTPException(
                status_code=404,
                detail="Proposal or approval record not found",
            ) from exc
        raise HTTPException(
            status_code=409,
            detail="Proposal is not approved for execution",
        ) from exc
    except ExecutionConflictError as exc:
        raise HTTPException(
            status_code=409,
            detail="Execution conflicts with current state",
        ) from exc
    except ExecutionIntegrityError as exc:
        message = str(exc)
        if "not found" in message.lower():
            raise HTTPException(
                status_code=404,
                detail="Execution record not found",
            ) from exc
        if "identity" in message.lower() or "principal" in message.lower():
            raise HTTPException(
                status_code=403,
                detail="Authenticated executor identity required",
            ) from exc
        raise HTTPException(
            status_code=422,
            detail="Execution integrity validation failed",
        ) from exc
    except ValueError as exc:
        raise HTTPException(
            status_code=422,
            detail="Invalid execution request",
        ) from exc
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Execution service unavailable",
        ) from exc


@router.post(
    "/proposals/{proposal_id}/claim",
    response_model=ExecutionClaimResponse,
)
def claim_approved_proposal(
    proposal_id: UUID,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    result = _call_gateway(
        claim_execution_from_database,
        str(proposal_id),
        identity["token_id"],
        executor_principal_id=identity["principal_id"],
    )
    return ExecutionClaimResponse(**result)


@router.post(
    "/{execution_id}/start",
    response_model=ExecutionStateResponse,
)
def start_claimed_execution(
    execution_id: UUID,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    result = _call_gateway(
        start_execution_from_database,
        str(execution_id),
        identity["token_id"],
        executor_principal_id=identity["principal_id"],
    )
    return ExecutionStateResponse(**result)


@router.post(
    "/{execution_id}/finish",
    response_model=ExecutionStateResponse,
    description=(
        "Records the authenticated executor's self-reported outcome. "
        "This does not independently verify external effects."
    ),
)
def finish_running_execution(
    execution_id: UUID,
    request: ExecutionFinishRequest,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    result = _call_gateway(
        finish_execution_from_database,
        str(execution_id),
        identity["token_id"],
        request.succeeded,
        executor_principal_id=identity["principal_id"],
    )
    return ExecutionStateResponse(**result)


@router.post(
    "/{execution_id}/cancel",
    response_model=ExecutionStateResponse,
    description=(
        "Requests cancellation. A cancellation request does not prove "
        "that an external operation has stopped."
    ),
)
def cancel_execution(
    execution_id: UUID,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    result = _call_gateway(
        request_execution_cancel_from_database,
        str(execution_id),
        identity["token_id"],
        executor_principal_id=identity["principal_id"],
    )
    return ExecutionStateResponse(**result)


@router.post(
    "/{execution_id}/confirm-cancel",
    response_model=ExecutionStateResponse,
    description=(
        "Records the authenticated executor's confirmation that "
        "the operation has stopped."
    ),
)
def confirm_cancelled_execution(
    execution_id: UUID,
    identity: dict[str, str] = Depends(require_identity("execute")),
):
    result = _call_gateway(
        confirm_execution_cancel_from_database,
        str(execution_id),
        identity["token_id"],
        executor_principal_id=identity["principal_id"],
    )
    return ExecutionStateResponse(**result)
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/executions.py
