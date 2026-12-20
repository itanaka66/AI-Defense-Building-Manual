# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 4: Adding to DB Initialization
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_claim_notification.py")
s = p.read_text()
old = '''def initialize_firewall_claim_notification_outbox(
    db_path: Path,
) -> None:
    """Initialize the dedicated schema at an explicitly supplied path."""
    with _connect(Path(db_path)) as conn:
        conn.executescript(SCHEMA)
'''
new = '''def initialize_schema(conn: sqlite3.Connection) -> None:
    """Initialize schema inside the caller's active transaction."""
    if not conn.in_transaction:
        raise RuntimeError("Active transaction required")

    buffer = ""
    for line in SCHEMA.splitlines(keepends=True):
        buffer += line
        if sqlite3.complete_statement(buffer):
            statement = buffer.strip()
            if statement:
                conn.execute(statement)
            buffer = ""

    if buffer.strip():
        raise ValueError("Incomplete SQL statement in schema")


def initialize_firewall_claim_notification_outbox(
    db_path: Path,
) -> None:
    """Initialize the dedicated schema at an explicitly supplied path."""
    with _connect(Path(db_path)) as conn:
        conn.execute("BEGIN IMMEDIATE")
        initialize_schema(conn)
        conn.commit()
'''
if old not in s:
    raise SystemExit("Expected initialization block not found; no changes made")
p.write_text(s.replace(old, new, 1))
print("CLAIM_NOTIFICATION_TRANSACTIONAL_SCHEMA_ADDED")
PY
