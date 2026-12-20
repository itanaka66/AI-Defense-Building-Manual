# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 133 — Chapter 2: Creating the Migration Tests
# Section: 2.1 Adding the Column While Keeping Existing Rows
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add migration tests from the old audit_logs schema to the shadow
# Changes: only the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py")
source = path.read_text()

needle = '''    def test_database_initialization_rolls_back_all_schema_changes_on_failure(self):
'''

addition = '''    def test_database_initialization_adds_audit_reason_preserving_legacy_rows(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "legacy-audit-test.db"
            conn = sqlite3.connect(db_path)
            try:
                conn.execute("""
                    CREATE TABLE audit_logs (
                        audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                        occurred_at TEXT NOT NULL,
                        actor TEXT NOT NULL,
                        action TEXT NOT NULL,
                        target_type TEXT NOT NULL,
                        target_id TEXT NOT NULL
                    )
                """)
                conn.execute(
                    """
                    INSERT INTO audit_logs (
                        occurred_at, actor, action, target_type, target_id
                    ) VALUES (?, ?, ?, ?, ?)
                    """,
                    (
                        "2026-11-30T00:00:00+00:00",
                        "legacy-actor",
                        "legacy-action",
                        "legacy-target",
                        "legacy-id",
                    ),
                )
                conn.commit()
            finally:
                conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            conn.row_factory = sqlite3.Row
            try:
                columns = {
                    row["name"]
                    for row in conn.execute(
                        "PRAGMA table_info(audit_logs)"
                    ).fetchall()
                }
                self.assertIn("reason", columns)

                rows = conn.execute(
                    """
                    SELECT audit_id, occurred_at, actor, action,
                           target_type, target_id, reason
                    FROM audit_logs
                    """
                ).fetchall()
                self.assertEqual(len(rows), 1)
                self.assertEqual(rows[0]["actor"], "legacy-actor")
                self.assertEqual(rows[0]["action"], "legacy-action")
                self.assertEqual(rows[0]["target_id"], "legacy-id")
                self.assertIsNone(rows[0]["reason"])
            finally:
                conn.close()

    def test_database_initialization_with_legacy_audit_schema_is_idempotent(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "legacy-audit-idempotent-test.db"
            conn = sqlite3.connect(db_path)
            try:
                conn.execute("""
                    CREATE TABLE audit_logs (
                        audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                        occurred_at TEXT NOT NULL,
                        actor TEXT NOT NULL,
                        action TEXT NOT NULL,
                        target_type TEXT NOT NULL,
                        target_id TEXT NOT NULL
                    )
                """)
                conn.execute(
                    """
                    INSERT INTO audit_logs (
                        occurred_at, actor, action, target_type, target_id
                    ) VALUES (?, ?, ?, ?, ?)
                    """,
                    (
                        "2026-11-30T00:00:00+00:00",
                        "legacy-actor",
                        "legacy-action",
                        "legacy-target",
                        "legacy-id",
                    ),
                )
                conn.commit()
            finally:
                conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                analysis_history.initialize_database()
                analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            try:
                self.assertEqual(
                    conn.execute(
                        "SELECT COUNT(*) FROM audit_logs"
                    ).fetchone()[0],
                    1,
                )
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
            finally:
                conn.close()

'''
if source.count(needle) != 1:
    raise SystemExit("Expected insertion point not found exactly once")

path.write_text(source.replace(needle, addition + needle, 1))
print("Added 2 legacy audit migration tests to Shadow.")
PY
