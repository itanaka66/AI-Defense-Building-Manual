# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 121 — Chapter 1: Checking the Current Behavior
# Section: 1.1 Migrating the Verification Table from the Old Format
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify migration from the old execution verification schema on a temporary DB
# Changes: yes (temporary DB only; the shadow itself and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")

conn.executescript("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY
);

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
        REFERENCES execution_records(execution_id)
);

INSERT INTO execution_records VALUES ('exec-old');

INSERT INTO execution_verifications VALUES (
    'verification-old', 'exec-old', 'old-verifier',
    'verified', 'manual', 'legacy-evidence', NULL,
    'legacy record', '2026-01-01T00:00:00+00:00'
);
""")

initialize_execution_verification_schema(conn)

columns = {
    row["name"]
    for row in conn.execute(
        "PRAGMA table_info(execution_verifications)"
    )
}

row = conn.execute(
    "SELECT verification_id, verifier_id, verifier_principal_id, reason "
    "FROM execution_verifications WHERE verification_id = 'verification-old'"
).fetchone()

print("principal_column_present:", "verifier_principal_id" in columns)
print("legacy_record:", tuple(row))
print("foreign_key_check:", conn.execute(
    "PRAGMA foreign_key_check"
).fetchall())

initialize_execution_verification_schema(conn)
print("repeat_initialization: OK")

conn.close()
PY
