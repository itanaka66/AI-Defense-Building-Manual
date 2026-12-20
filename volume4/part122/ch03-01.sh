# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 3: Dependency History and the Notification Outbox
# Section: 3.1 dependency_history
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make dependency_history schema initialization atomic
# Changes: yes (only the shadow's app/services/dependency_history.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/dependency_history.py \
  /var/tmp/dependency_history.py.before_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/dependency_history.py")
source = path.read_text()

old = '''def initialize_dependency_history(db_path: Path) -> None:
    """Create the feature schema at an explicitly supplied database path."""
    path = Path(db_path)
    path.parent.mkdir(parents=True, exist_ok=True)

    with _connect(path) as conn:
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
        raise ValueError("Incomplete SQL statement in dependency schema")


def initialize_dependency_history(db_path: Path) -> None:
    """Create the feature schema atomically at an explicit database path."""
    path = Path(db_path)
    path.parent.mkdir(parents=True, exist_ok=True)

    with _connect(path) as conn:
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
print("DEPENDENCY_HISTORY_TRANSACTION_REFACTOR_APPLIED")
PY

sed -n '35,100p' app/services/dependency_history.py
