# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 2: Initializing the Execution Table
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: remove the implicit commit from initialize_execution_schema
# Changes: yes (only the shadow's execution_gateway.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_gateway.py \
  /var/tmp/execution_gateway.py.before_initialize_schema_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

old = '''def initialize_execution_schema(conn: sqlite3.Connection) -> None:
    """Create the execution table on the explicitly supplied database."""
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript(EXECUTION_SCHEMA)
'''

new = '''def _execute_sql_script(
    conn: sqlite3.Connection,
    script: str,
) -> None:
    """Execute complete SQL statements without implicit script commits."""
    buffer = ""

    for line in script.splitlines():
        buffer += line + chr(10)
        if sqlite3.complete_statement(buffer):
            statement = buffer.strip()
            if statement:
                conn.execute(statement)
            buffer = ""

    if buffer.strip():
        raise ValueError("Incomplete SQL statement in execution schema")


def initialize_execution_schema(conn: sqlite3.Connection) -> None:
    """Create the execution schema while respecting caller-owned transactions."""
    conn.execute("PRAGMA foreign_keys = ON")
    owns_transaction = not conn.in_transaction

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")

        _execute_sql_script(conn, EXECUTION_SCHEMA)

        if owns_transaction:
            conn.commit()
    except Exception:
        if owns_transaction:
            conn.rollback()
        raise
'''

if source.count(old) != 1:
    raise SystemExit("INITIALIZER_SOURCE_NOT_UNIQUE: no changes made")

path.write_text(source.replace(old, new, 1))
print("EXECUTION_SCHEMA_TRANSACTION_REFACTOR_APPLIED")
PY

sed -n '45,100p' app/services/execution_gateway.py
