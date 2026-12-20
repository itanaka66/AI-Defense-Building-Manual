# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 4: Checks Before Putting It into Production
# Section: 4.2 Trying to Add the Table on a Temporary DB
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: shadow verification schema initialization
# Purpose: verify idempotency and constraints of the new table on a temporary DB
# Changes: SQLite DB in a temporary directory only. No production DB or production source changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services.execution_gateway import migrate_execution_schema
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

with tempfile.TemporaryDirectory(prefix="aidm-verification-migration-") as temp:
    db_path = Path(temp) / "migration-test.db"
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")

    conn.executescript("""
        CREATE TABLE action_proposals (
            proposal_id TEXT PRIMARY KEY,
            status TEXT NOT NULL,
            action_type TEXT NOT NULL,
            target_ip TEXT,
            ttl_seconds INTEGER,
            requires_human_approval INTEGER NOT NULL
        );

        CREATE TABLE action_approvals (
            approval_id TEXT PRIMARY KEY,
            proposal_id TEXT NOT NULL UNIQUE,
            decision TEXT NOT NULL
        );

        CREATE TABLE audit_logs (
            audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
            occurred_at TEXT NOT NULL,
            actor TEXT NOT NULL,
            action TEXT NOT NULL,
            target_type TEXT NOT NULL,
            target_id TEXT NOT NULL,
            reason TEXT
        );
    """)

    migrate_execution_schema(conn)
    initialize_execution_verification_schema(conn)
    migrate_execution_schema(conn)
    initialize_execution_verification_schema(conn)

    tables = {
        row["name"]
        for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    assert "execution_records" in tables
    assert "execution_verifications" in tables

    columns = [
        row["name"]
        for row in conn.execute("PRAGMA table_info(execution_records)")
    ]
    assert len(columns) == 10, columns

    foreign_keys = [
        dict(row)
        for row in conn.execute(
            "PRAGMA foreign_key_list(execution_verifications)"
        )
    ]
    assert any(
        row["table"] == "execution_records"
        and row["from"] == "execution_id"
        and row["to"] == "execution_id"
        and row["on_delete"] == "RESTRICT"
        for row in foreign_keys
    ), foreign_keys

    triggers = {
        row["name"]
        for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='trigger'"
        )
    }
    assert "trg_execution_verifications_no_update" in triggers
    assert "trg_execution_verifications_no_delete" in triggers

    print("INITIALIZATION_TWICE: PASS")
    print("EXECUTION_RECORD_COLUMNS:", len(columns))
    print("FOREIGN_KEY_RESTRICT: PASS")
    print("IMMUTABILITY_TRIGGERS: PASS")
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])

    conn.close()
PY
