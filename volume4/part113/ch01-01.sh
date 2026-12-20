# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 113 — Chapter 1: Building the Service
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a read-only dry-run service in the shadow environment
# Changes: shadow only (new file created)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cat > app/services/dry_run_service.py <<'PY'
"""Read-only dry-run service. Never performs external actions."""

from uuid import UUID

from app.services.execution_gateway import (
    ExecutionIntegrityError,
    ProposalNotApprovedError,
    _validate_action,
)
from app.services.mock_execution_adapter import simulate_action


def simulate_approved_proposal(conn, proposal_id: str) -> dict:
    """Simulate an approved proposal without changing persistent state."""
    try:
        proposal_id = str(UUID(proposal_id))
    except (ValueError, TypeError, AttributeError) as exc:
        raise ExecutionIntegrityError("Invalid proposal_id") from exc

    row = conn.execute(
        """
        SELECT p.proposal_id, p.status, p.action_type, p.target_ip,
               p.ttl_seconds, p.requires_human_approval, a.decision
        FROM action_proposals AS p
        JOIN action_approvals AS a ON a.proposal_id = p.proposal_id
        WHERE p.proposal_id = ?
        """,
        (proposal_id,),
    ).fetchone()

    if row is None:
        raise ProposalNotApprovedError(
            "Proposal or approval record not found"
        )

    if row["status"] != "approved" or row["decision"] != "approved":
        raise ProposalNotApprovedError(
            "Both proposal and approval must be approved"
        )

    _validate_action(row)

    result = simulate_action(
        row["action_type"],
        target_ip=row["target_ip"],
        ttl_seconds=row["ttl_seconds"],
    )

    return {
        "proposal_id": proposal_id,
        **result,
        "approval_checked": True,
        "persistent_state_changed": False,
    }
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dry_run_service.py
