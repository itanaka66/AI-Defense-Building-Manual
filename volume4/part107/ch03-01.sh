# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 3: Judging Verification Independence by the Executor's Principal ID
# Section: 3.1 Fixing the Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_verification_service.py
# Purpose: fix the tests to use executor_principal_id instead of executor_id
# Changes: 1 shadow test file only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

replacements = [
    (
        "                status TEXT NOT NULL\n",
        "                executor_principal_id TEXT,\n                status TEXT NOT NULL\n",
    ),
    (
        "                execution_id, executor_id, status\n",
        "                execution_id, executor_id, executor_principal_id, status\n",
    ),
    (
        "            ) VALUES (?, ?, ?)\n",
        "            ) VALUES (?, ?, ?, ?)\n",
    ),
    (
        '(self.execution_id, "executor-1", "succeeded"),',
        '(self.execution_id, "shared-executor-label", "executor-principal-1", "succeeded"),',
    ),
    (
        'self.record(verifier_principal_id="executor-1")',
        'self.record(verifier_principal_id="executor-principal-1")',
    ),
]

for old, new in replacements:
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"EXPECTED_ONE_MATCH: {old!r}; found={count}")
    source = source.replace(old, new, 1)

path.write_text(source)
print("VERIFICATION_PRINCIPAL_TESTS_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_execution_verification_service.py
