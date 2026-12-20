# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 1: A Function That Connects to a Specified Path
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import os
import tempfile
from pathlib import Path

target = Path("app/services/analysis_history.py")
source = target.read_text(encoding="utf-8")

anchor = '''@contextmanager
def _connection():
    conn = _connect()
    try:
        with conn:
            yield conn
    finally:
        conn.close()
'''

addition = '''

def _connect_for_path(db_path: Path) -> sqlite3.Connection:
    path = Path(db_path)
    if not path.is_file():
        raise FileNotFoundError("Specified database file does not exist")

    resolved = path.resolve(strict=True)
    conn = sqlite3.connect(
        resolved.as_uri() + "?mode=rw",
        uri=True,
        timeout=5.0,
    )
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute("PRAGMA busy_timeout = 5000")
    conn.execute("PRAGMA synchronous = FULL")
    return conn


@contextmanager
def _connection_for_path(db_path: Path):
    conn = _connect_for_path(db_path)
    try:
        with conn:
            yield conn
    finally:
        conn.close()
'''

if source.count(anchor) != 1:
    raise SystemExit("ABORT: insertion anchor count is not exactly one")

updated = source.replace(anchor, anchor + addition, 1)
ast.parse(updated)

backup = target.with_name(target.name + ".bak-dbpath")
if backup.exists():
    raise SystemExit("ABORT: backup already exists")
backup.write_text(source, encoding="utf-8")

fd, temp_name = tempfile.mkstemp(
    prefix=target.name + ".",
    suffix=".tmp",
    dir=str(target.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temp_name, target)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

ast.parse(target.read_text(encoding="utf-8"))
print("DB_PATH_CONNECTION_HELPER_ADDED")
print("BACKUP:", backup)
print("AST_PARSE_PASS")
PY
