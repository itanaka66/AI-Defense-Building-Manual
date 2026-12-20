# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 2: Independent Verification
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the verifier principal to the shadow's verification audit log
# Changes: only the shadow's execution_verification_service.py. A pre-change copy is saved in the same directory

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/app/services/execution_verification_service.py")
source = path.read_text()

old = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, ?, 'execution_verification', ?, ?)
            """,
            (
                verified_at,
                verifier_id,
                f"execution_verification_{result}",
                verification_id,
                reason.strip(),
            ),
'''

new = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id,
                reason, actor_principal_id
            ) VALUES (?, ?, ?, 'execution_verification', ?, ?, ?)
            """,
            (
                verified_at,
                verifier_id,
                f"execution_verification_{result}",
                verification_id,
                reason.strip(),
                verifier_principal_id,
            ),
'''

if source.count(old) != 1:
    raise SystemExit("Target code not found uniquely; no changes made")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"Aborted because a backup already exists: {backup}")

shutil.copy2(path, backup)
path.write_text(source.replace(old, new, 1))
print("Updated the Shadow service file")
print(f"Backup: {backup}")
PY
