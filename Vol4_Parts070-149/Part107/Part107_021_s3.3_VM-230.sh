# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_verification_api.py
# Purpose: correctly separate the executor principal in the API integration tests
# Changes: 1 shadow test file only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_api.py")
source = path.read_text()

replacements = [
    (
        "                executor_id TEXT NOT NULL,\n"
        "                status TEXT NOT NULL\n",
        "                executor_id TEXT NOT NULL,\n"
        "                executor_principal_id TEXT,\n"
        "                status TEXT NOT NULL\n",
    ),
    (
        "                    (execution_id, executor_id, status)\n"
        "                VALUES (?, 'executor-principal', 'succeeded')\n",
        "                    (execution_id, executor_id, executor_principal_id, status)\n"
        "                VALUES (?, 'shared-executor-label', 'executor-principal', 'succeeded')\n",
    ),
]

for old, new in replacements:
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"EXPECTED_ONE_MATCH: found={count}")
    source = source.replace(old, new, 1)

path.write_text(source)
print("VERIFICATION_API_PRINCIPAL_FIXTURE_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_execution_verification_api.py
