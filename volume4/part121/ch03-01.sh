# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 3: Initializing the Execution Verification Table
# Section: 3.1 Fixing It
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make verification schema initialization transaction-aware
# Changes: yes (only the shadow's execution_verification.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_verification.py \
  /var/tmp/execution_verification.py.before_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification.py")
source = path.read_text()

start = source.index("def initialize_execution_verification_schema(")

replacement = '''def _execute_schema_statements(
    conn: sqlite3.Connection,
    script: str,
) -> None:
    """Execute complete SQL statements without implicit script commits."""
    buffer = ""

    for line in script.splitlines():
        buffer += line + "\\\\n"
        if sqlite3.complete_statement(buffer):
            statement = buffer.strip()
            if statement:
                conn.execute(statement)
            buffer = ""

    if buffer.strip():
        raise ValueError("Incomplete SQL statement in verification schema")


def initialize_execution_verification_schema(
    conn: sqlite3.Connection,
) -> None:
    """Create append-only verification history schema atomically."""
    owns_transaction = not conn.in_transaction

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")

        _execute_schema_statements(conn, VERIFICATION_SCHEMA)

        columns = {
            row["name"]
            for row in conn.execute(
                "PRAGMA table_info(execution_verifications)"
            ).fetchall()
        }
        if "verifier_principal_id" not in columns:
            conn.execute(
                "ALTER TABLE execution_verifications "
                "ADD COLUMN verifier_principal_id TEXT"
            )

        if owns_transaction:
            conn.commit()
    except Exception:
        if owns_transaction:
            conn.rollback()
        raise
'''

path.write_text(source[:start] + replacement)
print("VERIFICATION_SCHEMA_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_verification_service \
  tests.test_execution_verification_api -v
