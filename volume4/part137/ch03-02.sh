# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 3: Approval and Rejection
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: propagate the authenticated principal from the approval API to the service
# Changes: only the shadow's approvals.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/app/api/approvals.py")
source = path.read_text()

old = '''            decision,
            actor,
            request.reason if request is not None else None,
'''
new = '''            decision,
            actor,
            identity["principal_id"],
            request.reason if request is not None else None,
'''

if source.count(old) != 1:
    raise SystemExit("Service call site not found uniquely; change aborted")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"Aborted because a backup already exists: {backup}")

shutil.copy2(path, backup)
path.write_text(source.replace(old, new, 1))

print("Updated the Shadow approval API")
print(f"Backup: {backup}")
PY
