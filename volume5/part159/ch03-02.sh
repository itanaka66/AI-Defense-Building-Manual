# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 3: Running Inside the Caller's Transaction
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()
marker = "def claim_execution_for_authorization(\n"
if source.count(marker) != 1:
    raise SystemExit("Expected exactly one authorization claim function")

prefix = source[:source.index(marker)]
replacement = '''def claim_execution_for_authorization_in_transaction(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
    executor_principal_id: str,
) -> dict:
    """Claim an approved proposal inside the caller-owned transaction."""
    if not conn.in_transaction:
        raise ExecutionIntegrityError(
            "Authorization claim requires an active caller-owned transaction"
        )

    proposal_id = _validate_uuid(proposal_id, "proposal_id")
    executor_id = _validate_executor(executor_id)
    executor_principal_id = _validate_executor_principal(
        executor_principal_id
    )

    claimed = claim_execution(
        conn,
        proposal_id,
        executor_id,
        executor_principal_id=executor_principal_id,
    )

    approval_rows = conn.execute(
        """
        SELECT approval_id, decision
        FROM action_approvals
        WHERE proposal_id = ?
        """,
        (proposal_id,),
    ).fetchall()

    if len(approval_rows) != 1:
        raise ExecutionIntegrityError(
            "Exactly one approval record is required"
        )

    approval_id = approval_rows[0]["approval_id"]
    if approval_rows[0]["decision"] != "approved":
        raise ExecutionIntegrityError(
            "Approval identity is invalid or not approved"
        )
    try:
        approval_id = _validate_uuid(approval_id, "approval_id")
    except ValueError as exc:
        raise ExecutionIntegrityError(
            "Approval identity is invalid"
        ) from exc

    proposal_row = conn.execute(
        """
        SELECT action_type, target_ip, ttl_seconds
        FROM action_proposals
        WHERE proposal_id = ?
        """,
        (proposal_id,),
    ).fetchone()
    if proposal_row is None:
        raise ExecutionIntegrityError(
            "Claimed proposal metadata is missing"
        )

    audit_rows = conn.execute(
        """
        SELECT audit_id
        FROM audit_logs
        WHERE action = 'action_approved'
          AND target_type = 'action_proposal'
          AND target_id = ?
        ORDER BY audit_id
        """,
        (proposal_id,),
    ).fetchall()

    if len(audit_rows) != 1:
        raise ExecutionIntegrityError(
            "Exactly one approval audit event is required"
        )

    audit_id = audit_rows[0]["audit_id"]
    if (
        isinstance(audit_id, bool)
        or not isinstance(audit_id, int)
        or audit_id <= 0
    ):
        raise ExecutionIntegrityError(
            "Approval audit identity is invalid"
        )

    return {
        **claimed,
        "approval_id": approval_id,
        "audit_id": str(audit_id),
        "action_type": proposal_row["action_type"],
        "target_ip": proposal_row["target_ip"],
        "ttl_seconds": proposal_row["ttl_seconds"],
    }


def claim_execution_for_authorization(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
    executor_principal_id: str,
) -> dict:
    """Claim an approved proposal and bind its approval audit identity atomically."""
    if conn.in_transaction:
        raise ExecutionIntegrityError(
            "Authorization claim requires ownership of a fresh transaction"
        )

    try:
        conn.execute("BEGIN IMMEDIATE")
        result = claim_execution_for_authorization_in_transaction(
            conn,
            proposal_id,
            executor_id,
            executor_principal_id,
        )
        conn.commit()
        return result
    except Exception:
        if conn.in_transaction:
            conn.rollback()
        raise
'''
path.write_text(prefix + replacement)
print("Updated authorization claim transaction helpers")
PY
