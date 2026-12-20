# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 2: The Claiming Function
# Section: 2.1 Adding the Function
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && cat >> app/services/execution_gateway.py <<'PY'


def claim_execution_for_authorization(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
    executor_principal_id: str,
) -> dict:
    """Claim an approved proposal and bind its approval audit identity atomically."""
    proposal_id = _validate_uuid(proposal_id, "proposal_id")
    executor_id = _validate_executor(executor_id)
    executor_principal_id = _validate_executor_principal(
        executor_principal_id
    )

    if conn.in_transaction:
        raise ExecutionIntegrityError(
            "Authorization claim requires ownership of a fresh transaction"
        )

    try:
        conn.execute("BEGIN IMMEDIATE")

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
        if (
            not isinstance(approval_id, str)
            or not approval_id
            or len(approval_id) > 128
            or approval_rows[0]["decision"] != "approved"
        ):
            raise ExecutionIntegrityError(
                "Approval identity is invalid or not approved"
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

        conn.commit()

        return {
            **claimed,
            "approval_id": approval_id,
            "audit_id": str(audit_id),
            "target_ip": None,
            "ttl_seconds": None,
        }

    except Exception:
        if conn.in_transaction:
            conn.rollback()
        raise
PY
