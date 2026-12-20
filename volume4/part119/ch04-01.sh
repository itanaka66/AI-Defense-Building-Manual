# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 4: Always Closing SQLite Connections
# Section: 4.1 Fixing Connection Management
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: close the shadow API token DB connection automatically
# Changes: only the shadow's app/services/api_tokens.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

if "from contextlib import contextmanager" in source:
    raise SystemExit("CONTEXTMANAGER_IMPORT_ALREADY_EXISTS")

if "def _connection(" in source:
    raise SystemExit("CONNECTION_MANAGER_ALREADY_EXISTS")

source = source.replace(
    "import sqlite3\n",
    "import sqlite3\nfrom contextlib import contextmanager\n",
    1,
)

marker = "\n\ndef initialize_api_token_store() -> None:\n"
manager = '''

@contextmanager
def _connection():
    conn = _connect()
    try:
        with conn:
            yield conn
    finally:
        conn.close()
'''

if marker not in source:
    raise SystemExit("INSERTION_POINT_NOT_FOUND")

source = source.replace(marker, manager + marker, 1)

count = source.count("with _connect() as conn:")
if count != 6:
    raise SystemExit(f"UNEXPECTED_CONNECTION_COUNT: {count}")

source = source.replace(
    "with _connect() as conn:",
    "with _connection() as conn:",
)

path.write_text(source)
print("CONNECTION_MANAGER_ADDED")
print("CONNECTION_BLOCKS_REPLACED:", count)
PY
