# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 159 — Chapter 4: Separating the Approver from the Executor
# Section: 4.1 Adding the Principal Comparison
# Run on: VM 230
# Script 2 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/execution_gateway.py")
s = p.read_text()

old = '''        SELECT audit_id
        FROM audit_logs
        WHERE action = 'action_approved'
'''
new = '''        SELECT audit_id, actor_principal_id
        FROM audit_logs
        WHERE action = 'action_approved'
'''
if s.count(old) != 1:
    raise SystemExit("Expected exactly one approval audit query")

s = s.replace(old, new, 1)

old = '''    audit_id = audit_rows[0]["audit_id"]
    if (
        isinstance(audit_id, bool)
        or not isinstance(audit_id, int)
        or audit_id <= 0
    ):
        raise ExecutionIntegrityError(
            "Approval audit identity is invalid"
        )

    return {
'''
new = '''    audit_id = audit_rows[0]["audit_id"]
    if (
        isinstance(audit_id, bool)
        or not isinstance(audit_id, int)
        or audit_id <= 0
    ):
        raise ExecutionIntegrityError(
            "Approval audit identity is invalid"
        )

    approval_principal_id = audit_rows[0]["actor_principal_id"]
    if (
        not isinstance(approval_principal_id, str)
        or not approval_principal_id.strip()
        or approval_principal_id != executor_principal_id
    ):
        raise ExecutionIntegrityError(
            "Approver and executor principals must be distinct"
        )

    return {
'''
if s.count(old) != 1:
    raise SystemExit("Expected exactly one approval audit validation block")

p.write_text(s.replace(old, new, 1))
print("Updated approver/executor principal separation")
PY
