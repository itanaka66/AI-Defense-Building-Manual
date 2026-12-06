# Run on: ai-defense-manager VM
# Run as: root
# Purpose: reproduce in memory the migration of old execution_records with verification history
# Changes: none (in-memory SQLite DB only)

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

from app.services.execution_gateway import migrate_execution_schema
from app.services.execution_verification import initialize_execution_verification_schema

conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")

conn.executescript("""
CREATE TABLE action_proposals (
    proposal_id TEXT PRIMARY KEY
);

CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY,
    proposal_id TEXT NOT NULL UNIQUE,
    executor_id TEXT NOT NULL,
    action_type TEXT NOT NULL,
    target_ip TEXT,
    ttl_seconds INTEGER,
    status TEXT NOT NULL CHECK (
        status IN ('claimed', 'executing', 'succeeded', 'failed')
    ),
    claimed_at TEXT NOT NULL,
    started_at TEXT,
    completed_at TEXT
);

INSERT INTO action_proposals VALUES ('proposal-1');

INSERT INTO execution_records VALUES (
    'execution-1', 'proposal-1', 'executor-1',
    'notify', NULL, NULL, 'succeeded',
    '2026-01-01T00:00:00+00:00',
    '2026-01-01T00:00:01+00:00',
    '2026-01-01T00:00:02+00:00'
);
""")

initialize_execution_verification_schema(conn)

conn.execute("""
INSERT INTO execution_verifications (
    verification_id, execution_id, verifier_id,
    verifier_principal_id, result, evidence_type,
    evidence_ref, reason, verified_at
) VALUES (
    'verification-1', 'execution-1', 'verifier-1',
    'verifier-principal-1', 'verified', 'manual',
    'synthetic-evidence', 'migration test',
    '2026-01-01T00:00:03+00:00'
)
""")
conn.commit()

try:
    migrate_execution_schema(conn)
    print("migration: succeeded")
except Exception as exc:
    print("migration:", type(exc).__name__, str(exc))

print("execution_records:", conn.execute(
    "SELECT COUNT(*) FROM execution_records"
).fetchone()[0])
print("execution_verifications:", conn.execute(
    "SELECT COUNT(*) FROM execution_verifications"
).fetchone()[0])
print("foreign_key_check:", conn.execute(
    "PRAGMA foreign_key_check"
).fetchall())
print("integrity_check:", conn.execute(
    "PRAGMA integrity_check"
).fetchone()[0])

conn.close()
PY
