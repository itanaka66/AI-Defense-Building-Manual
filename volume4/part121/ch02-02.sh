# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 2: Migrating the Execution Records
# Section: 2.1 Fixing It
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: separate transaction ownership in the execution schema migration
# Changes: yes (only the shadow's execution_gateway.py; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

start = source.index("def migrate_execution_schema(")
end = source.index("\n\ndef _validate_uuid(", start)

replacement = '''def _migrate_execution_schema_in_transaction(
    conn: sqlite3.Connection,
) -> None:
    """Apply execution schema migration inside the caller's transaction."""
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


def migrate_execution_schema(conn: sqlite3.Connection) -> None:
    """Migrate execution records, respecting any caller-owned transaction."""
    conn.execute("PRAGMA foreign_keys = ON")

    owns_transaction = not conn.in_transaction

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")

        _migrate_execution_schema_in_transaction(conn)

        if owns_transaction:
            conn.commit()
    except Exception:
        if owns_transaction:
            conn.rollback()
        raise
'''

path.write_text(source[:start] + replacement + source[end:])
print("MIGRATION_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_execution_gateway.TestExecutionStateMigration -v
