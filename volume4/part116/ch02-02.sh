# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 2: The Execution Verification Table
# Section: 2.2 Rebuilding from an Old-Format Table
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify initialization and re-running on an old verification table
# Changes: temporary DB only (shadow DB and production DB are not changed)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

with tempfile.TemporaryDirectory() as tmp:
    db = Path(tmp) / "migration-test.db"
    conn = sqlite3.connect(db)
    conn.row_factory = sqlite3.Row

    conn.execute("""
        CREATE TABLE execution_records (
            execution_id TEXT PRIMARY KEY
        )
    """)
    conn.execute("""
        CREATE TABLE execution_verifications (
            verification_id TEXT PRIMARY KEY,
            execution_id TEXT NOT NULL,
            verifier_id TEXT NOT NULL,
            result TEXT NOT NULL,
            evidence_type TEXT NOT NULL,
            evidence_ref TEXT,
            evidence_sha256 TEXT,
            reason TEXT NOT NULL,
            verified_at TEXT NOT NULL,
            FOREIGN KEY (execution_id)
                REFERENCES execution_records(execution_id),
            CHECK (evidence_ref IS NOT NULL OR evidence_sha256 IS NOT NULL)
        )
    """)

    initialize_execution_verification_schema(conn)
    initialize_execution_verification_schema(conn)

    columns = {
        row["name"]
        for row in conn.execute(
            "PRAGMA table_info(execution_verifications)"
        )
    }
    triggers = {
        row["name"]
        for row in conn.execute("""
            SELECT name FROM sqlite_master
            WHERE type = 'trigger'
              AND tbl_name = 'execution_verifications'
        """)
    }

    print("PRINCIPAL_COLUMN:", "verifier_principal_id" in columns)
    print("TRIGGER_COUNT:", len(triggers))
    print("TRIGGERS:", sorted(triggers))

    assert "verifier_principal_id" in columns
    assert len(triggers) == 4

    conn.close()

print("LEGACY_SCHEMA_REINITIALIZATION_OK")
PY
