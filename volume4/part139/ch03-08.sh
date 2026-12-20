# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the mock target name in the failure transaction test
# Changes: only 1 place in the shadow test file. No effect on production

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path(
    "/var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py"
)
source = path.read_text()

old = '"app.services.execution_verification.VERIFICATION_SCHEMA"'
new = '"app.services.execution_verification.VERIFICATION_GUARD_SCHEMA"'

if source.count(old) != 1:
    raise SystemExit("ABORT: expected patch target was not found exactly once")

updated = source.replace(old, new, 1)
compile(updated, str(path), "exec")
path.write_text(updated)

print("Updated mock target")
print("Python syntax: OK")
PY
