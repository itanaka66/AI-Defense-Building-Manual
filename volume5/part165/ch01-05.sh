# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.4 A Function That Migrates the Existing Table
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_outbox.py")
s = p.read_text()
start = s.index("def initialize_schema(")
end = s.index("\ndef enqueue_authorization(", start)

replacement = '''def _migrate_status_constraint(conn: sqlite3.Connection) -> None:
    row = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type='table' AND name='firewall_authorization_outbox'"
    ).fetchone()
    if row is None:
        return

    table_sql = row[0] or ""
    if "'expired'" in table_sql.lower():
        return
    if "'pending'" not in table_sql.lower() or "'registered'" not in table_sql.lower():
        raise AuthorizationOutboxError(
            "Unrecognized authorization outbox status constraint"
        )

    columns = [
        item[1]
        for item in conn.execute(
            "PRAGMA table_info(firewall_authorization_outbox)"
        ).fetchall()
    ]
    expected = [
        "operation_id", "execution_id", "jti", "token",
        "request_digest", "status", "created_at",
        "registered_at", "response_json",
    ]
    if columns != expected:
        raise AuthorizationOutboxError(
            "Unexpected authorization outbox table layout"
        )

    conn.execute("""
        CREATE TABLE firewall_authorization_outbox_new (
            operation_id TEXT PRIMARY KEY,
            execution_id TEXT NOT NULL UNIQUE,
            jti TEXT NOT NULL UNIQUE,
            token TEXT NOT NULL,
            request_digest TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'pending'
                CHECK(status IN ('pending', 'registered', 'expired')),
            created_at TEXT NOT NULL,
            registered_at TEXT,
            response_json TEXT,
            FOREIGN KEY(execution_id)
                REFERENCES execution_records(execution_id)
        )
    """)
    conn.execute("""
        INSERT INTO firewall_authorization_outbox_new (
            operation_id, execution_id, jti, token, request_digest,
            status, created_at, registered_at, response_json
        )
        SELECT
            operation_id, execution_id, jti, token, request_digest,
            status, created_at, registered_at, response_json
        FROM firewall_authorization_outbox
    """)
    conn.execute("DROP TABLE firewall_authorization_outbox")
    conn.execute(
        "ALTER TABLE firewall_authorization_outbox_new "
        "RENAME TO firewall_authorization_outbox"
    )


def initialize_schema(conn: sqlite3.Connection) -> None:
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Outbox schema initialization requires an active transaction"
        )

    savepoint = "firewall_authorization_outbox_migration"
    conn.execute(f"SAVEPOINT {savepoint}")
    try:
        statement = ""
        for line in SCHEMA.splitlines():
            statement += line + "\\\\n"
            if sqlite3.complete_statement(statement):
                sql = statement.strip()
                if sql:
                    conn.execute(sql)
                statement = ""

        if statement.strip():
            raise AuthorizationOutboxError("Incomplete Outbox schema statement")

        _migrate_status_constraint(conn)
        if conn.execute("PRAGMA foreign_key_check").fetchall():
            raise AuthorizationOutboxError(
                "Foreign-key violations detected during Outbox migration"
            )
        conn.execute(f"RELEASE SAVEPOINT {savepoint}")
    except Exception as exc:
        conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
        conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        if isinstance(exc, AuthorizationOutboxError):
            raise
        raise AuthorizationOutboxError(
            "Authorization outbox schema migration failed"
        ) from exc

'''
p.write_text(s[:start] + replacement + s[end:])
print("Migration function installed.")
PY
