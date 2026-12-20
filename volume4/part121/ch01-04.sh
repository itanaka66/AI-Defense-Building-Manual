# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 1: Checking the Current Behavior
# Section: 1.3 A Way Without executescript()
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root (Python as the ai-defense service user)
# Purpose: verify the safety of a DDL execution method without executescript
# Changes: yes (only in memory of the temporary DB; the shadow itself and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import VERIFICATION_SCHEMA

def split_sql(script):
    statements = []
    buffer = ""

    for line in script.splitlines():
        buffer += line + "\n"
        if sqlite3.complete_statement(buffer):
            statement = buffer.strip()
            if statement:
                statements.append(statement)
            buffer = ""

    if buffer.strip():
        raise ValueError("Incomplete SQL statement")

    return statements

statements = split_sql(VERIFICATION_SCHEMA)

print("statement_count:", len(statements))
for index, statement in enumerate(statements, 1):
    print(index, statement.splitlines()[0][:100])

conn = sqlite3.connect(":memory:")
conn.execute("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY
)
""")

conn.execute("BEGIN IMMEDIATE")
for statement in statements:
    conn.execute(statement)

print("in_transaction_before_commit:", conn.in_transaction)
conn.rollback()

print("objects_after_rollback:", conn.execute("""
    SELECT type, name FROM sqlite_master
    WHERE name LIKE 'execution_verifications%'
       OR name LIKE 'trg_execution_verifications%'
""").fetchall())

conn.close()
PY
