# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.3 Creating the Table Without Committing the Transaction
# Run on: VM 230
# Script 4 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/firewall_authorization_outbox.py")
s = p.read_text()

old = '''def initialize_schema(conn: sqlite3.Connection) -> None:
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Outbox schema initialization requires an active transaction"
        )
    conn.executescript(SCHEMA)
'''

new = '''def initialize_schema(conn: sqlite3.Connection) -> None:
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Outbox schema initialization requires an active transaction"
        )

    statement = ""
    for line in SCHEMA.splitlines():
        statement += line + "\\\\n"
        if sqlite3.complete_statement(statement):
            sql = statement.strip()
            if sql:
                conn.execute(sql)
            statement = ""

    if statement.strip():
        raise AuthorizationOutboxError("Incomplete Outbox schema statement")
'''

if s.count(old) != 1:
    raise SystemExit("Expected exactly one initialize_schema implementation")

p.write_text(s.replace(old, new, 1))
print("Replaced executescript with transaction-preserving execute")
PY
