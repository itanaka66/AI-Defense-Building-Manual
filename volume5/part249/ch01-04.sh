# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 249 — Chapter 1: The Attempt Record
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services import analysis_history

with tempfile.TemporaryDirectory() as directory:
    test_db = Path(directory) / "initialize-test.db"
    original_db_path = analysis_history.DB_PATH
    try:
        analysis_history.DB_PATH = test_db
        analysis_history.initialize_database()
    finally:
        analysis_history.DB_PATH = original_db_path

    if not test_db.is_file():
        raise AssertionError("Temporary database was not created")

    conn = sqlite3.connect(test_db)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")

    tables = {
        row["name"]
        for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    required = {
        "firewall_authorization_outbox",
        "firewall_claim_outbox",
        "firewall_inspect_attempts",
        "firewall_inspect_evidence",
    }
    missing = required - tables
    if missing:
        raise AssertionError(f"Missing tables: {sorted(missing)}")

    foreign_keys = conn.execute(
        "PRAGMA foreign_key_list(firewall_inspect_attempts)"
    ).fetchall()
    if not any(
        row["table"] == "firewall_claim_outbox"
        and row["from"] == "operation_id"
        and row["to"] == "operation_id"
        for row in foreign_keys
    ):
        raise AssertionError("Attempt -> Claim Outbox foreign key missing")

    violations = conn.execute("PRAGMA foreign_key_check").fetchall()
    if violations:
        raise AssertionError(f"Foreign-key violations: {violations!r}")

    conn.close()

print("TEMP_DB_INITIALIZE_PASS")
print("REQUIRED_TABLES_PASS")
print("ATTEMPT_FOREIGN_KEY_PASS")
print("FOREIGN_KEY_CHECK_PASS")
PY
