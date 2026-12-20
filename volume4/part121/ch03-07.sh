# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 3: Initializing the Execution Verification Table
# Section: 3.2 Adding Tests
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (tests as the ai-defense service user)
# Purpose: fix newline generation of the test schema and run the failure transaction test
# Changes: yes (only the shadow's test file; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_verification_service.py")
source = path.read_text()

start = source.index("        invalid_schema = (\n")
end = source.index("        with patch(\n", start)

replacement = '''        invalid_schema = chr(10).join((
            "CREATE TABLE transaction_probe (id INTEGER PRIMARY KEY);",
            "INVALID SQL STATEMENT;",
        )) + chr(10)
'''

path.write_text(source[:start] + replacement + source[end:])
print("INVALID_SCHEMA_NEWLINES_FIXED")
PY

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_verification_service.TestExecutionVerificationService.test_failed_schema_initialization_preserves_caller_transaction -v
