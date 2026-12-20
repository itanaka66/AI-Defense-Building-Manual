# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 1: Adding a Column to the Analysis History
# Section: 1.2 Migration Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow analysis_history migration
# Purpose: verify old-schema compatibility, re-runnability and keeping existing data
# Changes: temporary DB in /tmp only. Production and the existing shadow DB are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.services import analysis_history

with tempfile.TemporaryDirectory(prefix="analysis-migration-test-") as tmp:
    db_path = Path(tmp) / "legacy.db"

    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    conn.executescript(analysis_history.SCHEMA)
    conn.execute(
        """
        INSERT INTO analysis_runs (
            run_id, request_id, created_at, severity, confidence,
            summary, recommended_action, reasoning, evidence_count, status
        ) VALUES ('legacy-run', 'legacy-request', '2026-01-01T00:00:00+00:00',
                  'low', 0.5, 'legacy', 'no_action', 'legacy', 1, 'completed')
        """
    )
    conn.commit()
    conn.close()

    with patch.object(analysis_history, "DB_PATH", db_path):
        analysis_history.initialize_database()
        analysis_history.initialize_database()

    conn = sqlite3.connect(db_path)
    columns = {
        row[1] for row in conn.execute("PRAGMA table_info(analysis_runs)")
    }
    row = conn.execute(
        "SELECT actor_principal_id FROM analysis_runs WHERE run_id='legacy-run'"
    ).fetchone()
    conn.close()

    assert "actor_principal_id" in columns
    assert row == (None,)
    print("MIGRATION_COLUMN_PRESENT")
    print("MIGRATION_IDEMPOTENT")
    print("LEGACY_ROW_PRESERVED_AS_NULL")
PY
