# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 5: All Tests
# Run on: VM 230
# Script 2 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the audit principal column to the execution verification API test DB
# Changes: only the shadow's test_execution_verification_api.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_api.py")
source = path.read_text()

old = '''                target_id TEXT NOT NULL,
                reason TEXT
            );
'''
new = '''                target_id TEXT NOT NULL,
                reason TEXT,
                actor_principal_id TEXT
            );
'''

if source.count(old) != 1:
    raise SystemExit("Aborted: target audit_logs fixture not found uniquely")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"Aborted because a backup already exists: {backup}")

shutil.copy2(path, backup)
path.write_text(source.replace(old, new, 1))

print("Updated the Execution Verification API test fixture")
print(f"Backup: {backup}")
PY
