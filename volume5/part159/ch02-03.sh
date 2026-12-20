# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 2: The Claiming Function
# Section: 2.2 Validating the Approval ID and the Block Content
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/execution_gateway.py")
s = p.read_text()
old = '''        approval_id = approval_rows[0]["approval_id"]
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
'''
new = '''        approval_id = approval_rows[0]["approval_id"]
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
'''
if old not in s:
    raise SystemExit("Expected approval validation block not found")
s = s.replace(old, new, 1)
s = s.replace('''            "target_ip": None,
            "ttl_seconds": None,
''', '''            "action_type": proposal_row["action_type"],
            "target_ip": proposal_row["target_ip"],
            "ttl_seconds": proposal_row["ttl_seconds"],
''', 1)
p.write_text(s)
PY
