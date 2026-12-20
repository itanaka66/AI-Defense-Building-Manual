# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 122 — Chapter 1: Initializing analysis_history
# Section: 1.1 A Helper That Runs the Schema Statement by Statement
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a helper that runs the SQL schema without an implicit commit
# Changes: yes (only the shadow's analysis_history.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

if "def _execute_schema_statements(" in source:
    raise SystemExit("HELPER_ALREADY_EXISTS: no changes made")

marker = "\ndef initialize_database() -> None:\n"
if source.count(marker) != 1:
    raise SystemExit("INITIALIZER_MARKER_NOT_UNIQUE: no changes made")

helper = '''
def _execute_schema_statements(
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
        raise ValueError("Incomplete SQL statement in schema")


'''

path.write_text(source.replace(marker, "\n" + helper + "def initialize_database() -> None:\n", 1))
print("HELPER_ADDED")
PY

sed -n '105,155p' app/services/analysis_history.py
