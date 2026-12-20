# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 1: The Module That Creates the Tables
# Section: 1.1 Creating the Module
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && test ! -e app/services/firewall_lifecycle.py && cat > app/services/firewall_lifecycle.py <<'PY'
import sqlite3


SCHEMA = """
CREATE TABLE IF NOT EXISTS firewall_lifecycle (
    operation_id TEXT PRIMARY KEY,
    request_digest TEXT NOT NULL CHECK(length(request_digest) = 64),
    status TEXT NOT NULL CHECK(status IN (
        'pending', 'active', 'expiry_observed', 'verifying',
        'completed', 'recovery_required', 'unknown'
    )),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    verified_at TEXT,
    FOREIGN KEY(operation_id)
        REFERENCES firewall_authorization_outbox(operation_id)
);

CREATE TABLE IF NOT EXISTS firewall_lifecycle_events (
    event_id TEXT PRIMARY KEY,
    operation_id TEXT NOT NULL,
    from_status TEXT CHECK(from_status IS NULL OR from_status IN (
        'pending', 'active', 'expiry_observed', 'verifying',
        'completed', 'recovery_required', 'unknown'
    )),
    to_status TEXT NOT NULL CHECK(to_status IN (
        'pending', 'active', 'expiry_observed', 'verifying',
        'completed', 'recovery_required', 'unknown'
    )),
    event_type TEXT NOT NULL CHECK(length(event_type) > 0),
    actor_principal_id TEXT NOT NULL CHECK(length(actor_principal_id) > 0),
    evidence_ref TEXT,
    details_json TEXT NOT NULL DEFAULT '{}'
        CHECK(json_valid(details_json)),
    occurred_at TEXT NOT NULL,
    FOREIGN KEY(operation_id)
        REFERENCES firewall_lifecycle(operation_id)
);

CREATE INDEX IF NOT EXISTS idx_firewall_lifecycle_status
    ON firewall_lifecycle(status, updated_at);

CREATE INDEX IF NOT EXISTS idx_firewall_lifecycle_events_operation
    ON firewall_lifecycle_events(operation_id, occurred_at);
"""


class FirewallLifecycleError(Exception):
    pass


def initialize_schema(conn: sqlite3.Connection) -> None:
    if not conn.in_transaction:
        raise FirewallLifecycleError(
            "Lifecycle schema initialization requires an active transaction"
        )

    savepoint = "firewall_lifecycle_schema_init"
    conn.execute(f"SAVEPOINT {savepoint}")
    try:
        statement = ""
        for line in SCHEMA.splitlines():
            statement += line + "\n"
            if sqlite3.complete_statement(statement):
                sql = statement.strip()
                if sql:
                    conn.execute(sql)
                statement = ""

        if statement.strip():
            raise FirewallLifecycleError(
                "Incomplete Lifecycle schema statement"
            )

        if conn.execute("PRAGMA foreign_key_check").fetchall():
            raise FirewallLifecycleError(
                "Foreign-key violations detected during Lifecycle initialization"
            )

        conn.execute(f"RELEASE SAVEPOINT {savepoint}")
    except Exception as exc:
        conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
        conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        if isinstance(exc, FirewallLifecycleError):
            raise
        raise FirewallLifecycleError(
            "Firewall Lifecycle schema initialization failed"
        ) from exc
PY
