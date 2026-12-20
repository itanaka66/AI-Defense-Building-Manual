# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 133 — Chapter 2: Creating the Migration Tests
# Section: 2.2 Rollback When a Later Migration Fails
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a rollback test for a failed old-DB migration with existing audit log rows
# Changes: only the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py")
source = path.read_text()

needle = '''    def test_database_initialization_rolls_back_all_schema_changes_on_failure(self):
'''

addition = '''    def test_legacy_audit_migration_rolls_back_reason_column_and_preserves_rows(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history, execution_gateway

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "legacy-audit-rollback-test.db"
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

            with (
                patch.object(analysis_history, "DB_PATH", db_path),
                patch.object(
                    execution_gateway,
                    "migrate_execution_schema",
                    side_effect=RuntimeError("injected migration failure"),
                ),
            ):
                with self.assertRaisesRegex(
                    RuntimeError, "injected migration failure"
                ):
                    analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            try:
                columns = {
                    row[1]
                    for row in conn.execute(
                        "PRAGMA table_info(audit_logs)"
                    ).fetchall()
                }
                self.assertNotIn("reason", columns)

                rows = conn.execute(
                    """
                    SELECT audit_id, occurred_at, actor, action,
                           target_type, target_id
                    FROM audit_logs
                    """
                ).fetchall()
                self.assertEqual(
                    rows,
                    [
                        (
                            1,
                            "2026-11-30T00:00:00+00:00",
                            "legacy-actor",
                            "legacy-action",
                            "legacy-target",
                            "legacy-id",
                        )
                    ],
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
print("Added legacy audit migration rollback test to Shadow.")
PY
