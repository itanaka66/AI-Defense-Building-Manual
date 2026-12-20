# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 1: A Function That Connects to a Specified Path
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from app.services.analysis_history import _connection_for_path

with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    db = root / "isolated-test.db"
    conn = sqlite3.connect(db)
    conn.execute("CREATE TABLE isolation_probe (value TEXT)")
    conn.execute("INSERT INTO isolation_probe VALUES ('test-only')")
    conn.commit()
    conn.close()

    with _connection_for_path(db) as conn:
        assert conn.execute("SELECT value FROM isolation_probe").fetchone()["value"] == "test-only"
        assert conn.execute("PRAGMA foreign_keys").fetchone()[0] == 1
        assert conn.execute("PRAGMA busy_timeout").fetchone()[0] == 5000
        assert conn.execute("PRAGMA synchronous").fetchone()[0] == 2

    missing = root / "must-not-be-created.db"
    try:
        with _connection_for_path(missing):
            raise AssertionError("Unexpected connection")
    except FileNotFoundError:
        pass
    assert not missing.exists()

print("EXPLICIT_DB_PATH_CONNECTION_PASS")
print("FOREIGN_KEYS_PASS")
print("BUSY_TIMEOUT_PASS")
print("SYNCHRONOUS_FULL_PASS")
print("NO_CREATE_ON_MISSING_DB_PASS")
PY
