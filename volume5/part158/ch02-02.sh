# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 2: Fixing the Approval Process
# Section: 2.2 The Approval Process
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/action_approval.py")
s = p.read_text()

old = '''        approval = conn.execute(
            "SELECT decision FROM action_approvals WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        if approval is None or approval["decision"] != "pending":
            raise ApprovalIntegrityError()
'''
new = '''        approval = conn.execute(
            "SELECT approval_id, decision FROM action_approvals WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        if approval is None or approval["decision"] != "pending":
            raise ApprovalIntegrityError()

        approval_id = approval["approval_id"]
        if not isinstance(approval_id, str) or not approval_id:
            raise ApprovalIntegrityError()
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: approval query did not match exactly once")

s = s.replace(old, new)

old = '''        conn.execute(
            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id,
                reason, actor_principal_id)
               VALUES (?, ?, ?, 'action_proposal', ?, ?, ?)""",
            (
                now,
                actor,
                f"action_{decision}",
                proposal_id,
                safe_reason,
                actor_principal_id,
            ),
        )

    return {
        "proposal_id": proposal_id,
        "decision": decision,
        "decided_by": actor,
        "decided_at": now,
    }
'''
new = '''        audit_cursor = conn.execute(
            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id,
                reason, actor_principal_id)
               VALUES (?, ?, ?, 'action_proposal', ?, ?, ?)""",
            (
                now,
                actor,
                f"action_{decision}",
                proposal_id,
                safe_reason,
                actor_principal_id,
            ),
        )
        audit_id = audit_cursor.lastrowid
        if not isinstance(audit_id, int) or audit_id <= 0:
            raise ApprovalIntegrityError()

    return {
        "proposal_id": proposal_id,
        "approval_id": approval_id,
        "audit_id": str(audit_id),
        "decision": decision,
        "decided_by": actor,
        "decided_at": now,
    }
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: audit insert/return block did not match exactly once")

s = s.replace(old, new)
compile(s, str(p), "exec")
p.write_text(s)
print("ACTION_APPROVAL_IDS_PATCHED")
PY
