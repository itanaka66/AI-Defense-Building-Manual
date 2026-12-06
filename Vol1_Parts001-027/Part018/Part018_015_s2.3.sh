cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text(encoding="utf-8")

source = source.replace(
    "import json\nimport sqlite3\n",
    "import sqlite3\nfrom contextlib import contextmanager\n",
)
source = source.replace(
    "\ndef initialize_database() -> None:\n",
    """
@contextmanager
def _connection():
    conn = _connect()
    try:
        with conn:
            yield conn
    finally:
        conn.close()


def initialize_database() -> None:
""",
)
source = source.replace("with _connect() as conn:", "with _connection() as conn:")

path.write_text(source, encoding="utf-8")
print("CONNECTION_CLOSE_PATCH_APPLIED")
PY
