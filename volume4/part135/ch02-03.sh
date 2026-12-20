# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.2 The Change
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: implement recording the principal in the recovery audit log
# Changes: only the shadow's analysis_history.py and execution_gateway.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

base = Path("/var/tmp/ai-defense-manager-shadow/app/services")

history_path = base / "analysis_history.py"
gateway_path = base / "execution_gateway.py"

history = history_path.read_text()
gateway = gateway_path.read_text()

old_history = '''            if "reason" not in audit_columns:
                conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

            analysis_columns = {
'''
new_history = '''            if "reason" not in audit_columns:
                conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
            if "actor_principal_id" not in audit_columns:
                conn.execute(
                    "ALTER TABLE audit_logs ADD COLUMN actor_principal_id TEXT"
                )

            analysis_columns = {
'''

old_gateway_check = '''        if "reason" not in columns:
            raise ExecutionIntegrityError(
                "Audit log reason column is unavailable"
            )

        completed_at = datetime.now(timezone.utc).isoformat()
'''
new_gateway_check = '''        if "reason" not in columns:
            raise ExecutionIntegrityError(
                "Audit log reason column is unavailable"
            )
        if "actor_principal_id" not in columns:
            raise ExecutionIntegrityError(
                "Audit log actor principal column is unavailable"
            )

        completed_at = datetime.now(timezone.utc).isoformat()
'''

old_gateway_insert = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, ?, 'execution', ?, ?)
'''
new_gateway_insert = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id,
                reason, actor_principal_id
            ) VALUES (?, ?, ?, 'execution', ?, ?, ?)
'''

old_gateway_values = '''                execution_id,
                reason,
            ),
'''
new_gateway_values = '''                execution_id,
                reason,
                recovery_principal_id,
            ),
'''

replacements = [
    (history, old_history, new_history, "analysis_history migration"),
    (gateway, old_gateway_check, new_gateway_check, "Recovery column check"),
    (gateway, old_gateway_insert, new_gateway_insert, "Recovery audit INSERT"),
    (gateway, old_gateway_values, new_gateway_values, "Recovery audit values"),
]

for source, old, new, label in replacements:
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: {label}: expected 1 match, found {count}")

new_history_text = history.replace(old_history, new_history, 1)
new_gateway_text = gateway
for old, new, label in (
    (old_gateway_check, new_gateway_check, "Recovery column check"),
    (old_gateway_insert, new_gateway_insert, "Recovery audit INSERT"),
    (old_gateway_values, new_gateway_values, "Recovery audit values"),
):
    new_gateway_text = new_gateway_text.replace(old, new, 1)

history_path.write_text(new_history_text)
gateway_path.write_text(new_gateway_text)

print("Shadow audit principal migration: updated")
print("Shadow recovery audit INSERT: updated")
PY
