# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 3: Approval and Rejection
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: require the principal in the action approval service and save it in the audit log
# Changes: only the shadow's action_approval.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/app/services/action_approval.py")
source = path.read_text()

old_signature = '''    actor: str,
    reason: str | None = None,
) -> dict:
'''
new_signature = '''    actor: str,
    actor_principal_id: str,
    reason: str | None = None,
) -> dict:
'''

old_validation = '''    if not isinstance(actor, str) or not actor or len(actor) > 128:
        raise ValueError("Invalid actor")
    if reason is not None:
'''
new_validation = '''    if not isinstance(actor, str) or not actor or len(actor) > 128:
        raise ValueError("Invalid actor")
    if (
        not isinstance(actor_principal_id, str)
        or not actor_principal_id
        or actor_principal_id != actor_principal_id.strip()
        or len(actor_principal_id) > 128
    ):
        raise ApprovalIntegrityError("Authenticated approval principal is required")
    if reason is not None:
'''

old_insert = '''            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id, reason)
               VALUES (?, ?, ?, 'action_proposal', ?, ?)""",
            (now, actor, f"action_{decision}", proposal_id, safe_reason),
'''
new_insert = '''            """INSERT INTO audit_logs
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
'''

for old, label in (
    (old_signature, "function signature"),
    (old_validation, "Actor validation"),
    (old_insert, "audit log INSERT"),
):
    if source.count(old) != 1:
        raise SystemExit(f"{label} not found uniquely; change aborted")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"Aborted because a backup already exists: {backup}")

shutil.copy2(path, backup)
updated = source.replace(old_signature, new_signature, 1)
updated = updated.replace(old_validation, new_validation, 1)
updated = updated.replace(old_insert, new_insert, 1)
path.write_text(updated)

print("Updated the Shadow Action Approval service")
print(f"Backup: {backup}")
PY
