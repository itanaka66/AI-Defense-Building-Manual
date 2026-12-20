# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 3: Dependency History and the Notification Outbox
# Section: 3.2 notification_outbox
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make notification_outbox schema initialization atomic
# Changes: yes (only the shadow's app/services/notification_outbox.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/notification_outbox.py \
  /var/tmp/notification_outbox.py.before_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/notification_outbox.py")
source = path.read_text()

old = '''def initialize_notification_outbox(db_path: Path) -> None:
    """Initialize schema only at the explicitly supplied path."""
    with _connect(Path(db_path)) as conn:
        conn.executescript(SCHEMA)
'''

new = '''def _execute_schema_statements(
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
        raise ValueError("Incomplete SQL statement in notification outbox schema")


def initialize_notification_outbox(db_path: Path) -> None:
    """Initialize schema atomically at the explicitly supplied path."""
    with _connect(Path(db_path)) as conn:
        conn.execute("BEGIN IMMEDIATE")
        try:
            _execute_schema_statements(conn, SCHEMA)
            conn.commit()
        except Exception:
            conn.rollback()
            raise
'''

if source.count(old) != 1:
    raise SystemExit("INITIALIZER_SOURCE_NOT_UNIQUE: no changes made")

path.write_text(source.replace(old, new, 1))
print("NOTIFICATION_OUTBOX_TRANSACTION_REFACTOR_APPLIED")
PY

sed -n '35,100p' app/services/notification_outbox.py
