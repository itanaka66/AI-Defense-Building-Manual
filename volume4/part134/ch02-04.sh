# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 2: Fixing the Initialization
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the shadow's initialize_database to a safe migration method for foreign key constraints
# Changes: only the shadow's analysis_history.py

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

old = '''def initialize_database() -> None:
    from app.services.execution_gateway import migrate_execution_schema
    from app.services.execution_verification import initialize_execution_verification_schema

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    with _connection() as conn:
        conn.execute("PRAGMA journal_mode = WAL")
        conn.execute("BEGIN IMMEDIATE")
        try:
            _execute_schema_statements(conn, SCHEMA)

            audit_columns = {
                row["name"]
                for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
            }
            if "reason" not in audit_columns:
                conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

            analysis_columns = {
                row["name"]
                for row in conn.execute("PRAGMA table_info(analysis_runs)").fetchall()
            }
            if "actor_principal_id" not in analysis_columns:
                conn.execute(
                    "ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT"
                )

            migrate_execution_schema(conn)
            initialize_execution_verification_schema(conn)
            conn.commit()
        except Exception:
            conn.rollback()
            raise
'''

new = '''def initialize_database() -> None:
    from app.services.execution_gateway import migrate_execution_schema
    from app.services.execution_verification import initialize_execution_verification_schema

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    with _connection() as conn:
        conn.execute("PRAGMA journal_mode = WAL")
        try:
            conn.execute("PRAGMA foreign_keys = OFF")
            conn.execute("BEGIN IMMEDIATE")
            _execute_schema_statements(conn, SCHEMA)

            audit_columns = {
                row["name"]
                for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
            }
            if "reason" not in audit_columns:
                conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

            analysis_columns = {
                row["name"]
                for row in conn.execute("PRAGMA table_info(analysis_runs)").fetchall()
            }
            if "actor_principal_id" not in analysis_columns:
                conn.execute(
                    "ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT"
                )

            migrate_execution_schema(conn)
            initialize_execution_verification_schema(conn)

            violations = conn.execute("PRAGMA foreign_key_check").fetchall()
            if violations:
                raise RuntimeError(
                    f"Foreign-key violations detected during database initialization: {violations!r}"
                )

            conn.commit()
        except Exception:
            if conn.in_transaction:
                conn.rollback()
            raise
        finally:
            try:
                if conn.in_transaction:
                    conn.rollback()
            finally:
                conn.execute("PRAGMA foreign_keys = ON")
                if conn.execute("PRAGMA foreign_keys").fetchone()[0] != 1:
                    raise RuntimeError(
                        "Failed to restore SQLite foreign-key enforcement"
                    )
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"Safety stop: replacement target is not exactly one (count={count}). File not changed."
    )

path.write_text(source.replace(old, new, 1))
print("replacement: succeeded")
print("replacement_count:", count)
PY
