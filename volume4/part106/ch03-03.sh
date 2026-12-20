# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.2 Recording It at claim
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: record the authenticated executor principal at claim
# Changes: shadow source only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

old_signature = '''def claim_execution(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
) -> dict:
'''
new_signature = '''def claim_execution(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
    executor_principal_id: str | None = None,
) -> dict:
'''

old_insert = '''            INSERT INTO execution_records (
                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at
            ) VALUES (?, ?, ?, ?, ?, ?, 'claimed', ?)
'''
new_insert = '''            INSERT INTO execution_records (
                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at,
                executor_principal_id
            ) VALUES (?, ?, ?, ?, ?, ?, 'claimed', ?, ?)
'''

old_values = '''                row["ttl_seconds"],
                claimed_at,
            ),
'''
new_values = '''                row["ttl_seconds"],
                claimed_at,
                executor_principal_id,
            ),
'''

if text.count(old_signature) != 1:
    raise SystemExit("CLAIM_SIGNATURE_NOT_UNIQUE")
if text.count(old_insert) != 1:
    raise SystemExit("CLAIM_INSERT_NOT_UNIQUE")
if text.count(old_values) != 1:
    raise SystemExit("CLAIM_VALUES_NOT_UNIQUE")

text = text.replace(old_signature, new_signature, 1)
text = text.replace(
    '    executor_id = _validate_executor(executor_id)\n\n    try:\n',
    '    executor_id = _validate_executor(executor_id)\n'
    '    if executor_principal_id is not None:\n'
    '        executor_principal_id = _validate_executor_principal(\n'
    '            executor_principal_id\n'
    '        )\n\n'
    '    try:\n',
    1,
)
text = text.replace(old_insert, new_insert, 1)
text = text.replace(old_values, new_values, 1)

path.write_text(text)
print("CLAIM_EXECUTOR_PRINCIPAL_PERSISTENCE_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py
