# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 3: Judging Verification Independence by the Executor's Principal ID
# Section: 3.1 Fixing the Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_verification_service.py
# Purpose: add a test rejecting old records whose executor_principal_id is NULL
# Changes: 1 shadow test file only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
lines = path.read_text().splitlines()

marker = "    def test_executing_state_cannot_be_verified(self):"
if lines.count(marker) != 1:
    raise SystemExit("TEST_INSERTION_MARKER_NOT_UNIQUE")

test_lines = [
    "    def test_legacy_execution_without_principal_cannot_be_verified(self):",
    "        self.conn.execute(",
    '            "UPDATE execution_records SET executor_principal_id = NULL "',
    '            "WHERE execution_id = ?",',
    "            (self.execution_id,),",
    "        )",
    "        self.conn.commit()",
    "",
    "        with self.assertRaises(ExecutionIntegrityError):",
    "            self.record()",
    "",
    "        self.assertEqual(",
    "            self.conn.execute(",
    '                "SELECT COUNT(*) FROM execution_verifications"',
    "            ).fetchone()[0],",
    "            0,",
    "        )",
    "",
]

index = lines.index(marker)
lines[index:index] = test_lines
path.write_text("\n".join(lines) + "\n")
print("LEGACY_EXECUTION_PRINCIPAL_TEST_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile tests/test_execution_verification_service.py
