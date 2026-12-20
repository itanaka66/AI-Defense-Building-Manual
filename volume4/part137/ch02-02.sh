# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 2: Independent Verification
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add principal audit record checks to the shadow's verification service tests
# Changes: only the shadow's test_execution_verification_service.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py")
source = path.read_text()

old_schema = '''                target_id TEXT NOT NULL,
                reason TEXT
            );
'''
new_schema = '''                target_id TEXT NOT NULL,
                reason TEXT,
                actor_principal_id TEXT
            );
'''

old_assert = '''        self.assertEqual(audit["actor"], "independent-verifier")
        self.assertEqual(
            audit["action"], "execution_verification_verified"
        )
'''
new_assert = '''        self.assertEqual(audit["actor"], "independent-verifier")
        self.assertEqual(
            audit["actor_principal_id"], "independent-principal"
        )
        self.assertEqual(
            audit["action"], "execution_verification_verified"
        )
'''

if source.count(old_schema) != 1:
    raise SystemExit("Aborted: test schema not found uniquely")
if source.count(old_assert) != 1:
    raise SystemExit("Aborted: assert in the success test not found uniquely")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"Aborted because a backup already exists: {backup}")

shutil.copy2(path, backup)
updated = source.replace(old_schema, new_schema, 1)
updated = updated.replace(old_assert, new_assert, 1)
path.write_text(updated)

print("Updated the Shadow tests")
print(f"Backup: {backup}")
PY
