# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 3: Checking the Principal ID at claim, start and finish
# Section: 3.2 Recording It at claim
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests/test_execution_gateway.py
# Purpose: sync the expected columns of the DB initialization test with the new schema
# Changes: shadow tests only. Production environment and DB are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
text = path.read_text()

old = '''                        "status", "claimed_at", "started_at", "completed_at",
                    ],
'''

new = '''                        "status", "claimed_at", "started_at", "completed_at",
                        "executor_principal_id",
                    ],
'''

if text.count(old) != 1:
    raise SystemExit("EXPECTED_COLUMN_LIST_NOT_UNIQUE")

path.write_text(text.replace(old, new, 1))
print("EXECUTION_SCHEMA_TEST_EXPECTATION_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGatewayDatabaseIntegration.test_database_initialization_creates_execution_schema_idempotently \
  -v
