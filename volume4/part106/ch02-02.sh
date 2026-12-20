# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 2: Adding executor_principal_id
# Section: 2.1 The Migration
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: prevent the column from being lost during rebuild and make the migration atomic
# Changes: 1 shadow source file only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

old_schema = '''    started_at TEXT,
    completed_at TEXT,
    FOREIGN KEY (proposal_id) REFERENCES action_proposals(proposal_id)
);'''

new_schema = '''    started_at TEXT,
    completed_at TEXT,
    executor_principal_id TEXT,
    FOREIGN KEY (proposal_id) REFERENCES action_proposals(proposal_id)
);'''

if text.count(old_schema) != 1:
    raise SystemExit("SCHEMA_ANCHOR_NOT_UNIQUE")

text = text.replace(old_schema, new_schema, 1)

start = text.index("def migrate_execution_schema(")
end = text.index("\n\ndef _validate_uuid", start)

new_function = '''def migrate_execution_schema(conn: sqlite3.Connection) -> None:
    """Safely migrate execution records while preserving identity metadata."""
    conn.execute("PRAGMA foreign_keys = ON")

    table = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type = 'table' AND name = 'execution_records'"
    ).fetchone()

    if table is None:
        conn.execute(EXECUTION_SCHEMA)
        return

    sql = (table[0] or "").lower()
    columns_present = {
        row[1]
        for row in conn.execute(
            "PRAGMA table_info(execution_records)"
        ).fetchall()
    }

    required = (
        "'cancel_requested'", "'cancelled'",
        "'timed_out'", "'recovery_required'",
    )
    needs_status_migration = not all(value in sql for value in required)
    needs_principal_column = (
        "executor_principal_id" not in columns_present
    )

    if not needs_status_migration and not needs_principal_column:
        return

    try:
        conn.execute("BEGIN IMMEDIATE")

        if needs_principal_column:
            conn.execute(
                "ALTER TABLE execution_records "
                "ADD COLUMN executor_principal_id TEXT"
            )

        if needs_status_migration:
            columns = (
                "execution_id, proposal_id, executor_id, action_type, "
                "target_ip, ttl_seconds, status, claimed_at, started_at, "
                "completed_at, executor_principal_id"
            )

            new_table_sql = EXECUTION_SCHEMA.replace(
                "CREATE TABLE IF NOT EXISTS execution_records",
                "CREATE TABLE execution_records_new",
                1,
            )

            conn.execute(new_table_sql)
            conn.execute(
                f"INSERT INTO execution_records_new ({columns}) "
                f"SELECT {columns} FROM execution_records"
            )
            conn.execute("DROP TABLE execution_records")
            conn.execute(
                "ALTER TABLE execution_records_new "
                "RENAME TO execution_records"
            )

        violations = conn.execute("PRAGMA foreign_key_check").fetchall()
        if violations:
            raise ExecutionIntegrityError(
                "Foreign-key violations detected during execution migration"
            )

        conn.commit()
    except Exception:
        conn.rollback()
        raise
'''

text = text[:start] + new_function + text[end:]
path.write_text(text)

print("MIGRATION_FUNCTION_REPLACED")
print("EXECUTION_SCHEMA_EXTENDED")
PY

# Syntax check
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py

echo "PY_COMPILE=PASS"
