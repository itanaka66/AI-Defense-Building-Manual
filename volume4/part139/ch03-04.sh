# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the verification schema initialization order
# Changes: only the shadow's execution_verification.py. No change to production

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path(
    "/var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py"
)

source = path.read_text()

old = '''VERIFICATION_SCHEMA = """
CREATE TABLE IF NOT EXISTS execution_verifications (
    verification_id TEXT PRIMARY KEY,
    execution_id TEXT NOT NULL,
    verifier_id TEXT NOT NULL,
    verifier_principal_id TEXT,
    result TEXT NOT NULL CHECK (
        result IN ('verified', 'failed', 'inconclusive')
    ),
    evidence_type TEXT NOT NULL,
    evidence_ref TEXT,
    evidence_sha256 TEXT,
    reason TEXT NOT NULL,
    verified_at TEXT NOT NULL,
    FOREIGN KEY (execution_id)
        REFERENCES execution_records(execution_id)
        ON DELETE RESTRICT,
    CHECK (
        evidence_ref IS NOT NULL OR evidence_sha256 IS NOT NULL
    )
);

CREATE INDEX IF NOT EXISTS idx_execution_verifications_execution
    ON execution_verifications(execution_id, verified_at);

CREATE INDEX IF NOT EXISTS idx_execution_verifications_result
    ON execution_verifications(result, verified_at);

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_require_principal
BEFORE INSERT ON execution_verifications
WHEN NEW.verifier_principal_id IS NULL
  OR length(trim(NEW.verifier_principal_id)) = 0
BEGIN
    SELECT RAISE(ABORT, 'verifier principal is required');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_valid_evidence_type
BEFORE INSERT ON execution_verifications
WHEN NEW.evidence_type NOT IN (
    'external_api', 'firewall_state', 'system_log',
    'mock_evidence', 'manual'
)
BEGIN
    SELECT RAISE(ABORT, 'unsupported evidence type');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_update
BEFORE UPDATE ON execution_verifications
BEGIN
    SELECT RAISE(ABORT, 'execution verification records are immutable');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_delete
BEFORE DELETE ON execution_verifications
BEGIN
    SELECT RAISE(ABORT, 'execution verification records are immutable');
END;
"""
'''

new = '''VERIFICATION_TABLE_SCHEMA = """
CREATE TABLE IF NOT EXISTS execution_verifications (
    verification_id TEXT PRIMARY KEY,
    execution_id TEXT NOT NULL,
    verifier_id TEXT NOT NULL,
    verifier_principal_id TEXT,
    result TEXT NOT NULL CHECK (
        result IN ('verified', 'failed', 'inconclusive')
    ),
    evidence_type TEXT NOT NULL,
    evidence_ref TEXT,
    evidence_sha256 TEXT,
    reason TEXT NOT NULL,
    verified_at TEXT NOT NULL,
    FOREIGN KEY (execution_id)
        REFERENCES execution_records(execution_id)
        ON DELETE RESTRICT,
    CHECK (
        evidence_ref IS NOT NULL OR evidence_sha256 IS NOT NULL
    )
);
"""

VERIFICATION_GUARD_SCHEMA = """
CREATE INDEX IF NOT EXISTS idx_execution_verifications_execution
    ON execution_verifications(execution_id, verified_at);

CREATE INDEX IF NOT EXISTS idx_execution_verifications_result
    ON execution_verifications(result, verified_at);

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_require_principal
BEFORE INSERT ON execution_verifications
WHEN NEW.verifier_principal_id IS NULL
  OR length(trim(NEW.verifier_principal_id)) = 0
BEGIN
    SELECT RAISE(ABORT, 'verifier principal is required');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_valid_evidence_type
BEFORE INSERT ON execution_verifications
WHEN NEW.evidence_type NOT IN (
    'external_api', 'firewall_state', 'system_log',
    'mock_evidence', 'manual'
)
BEGIN
    SELECT RAISE(ABORT, 'unsupported evidence type');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_update
BEFORE UPDATE ON execution_verifications
BEGIN
    SELECT RAISE(ABORT, 'execution verification records are immutable');
END;

CREATE TRIGGER IF NOT EXISTS trg_execution_verifications_no_delete
BEFORE DELETE ON execution_verifications
BEGIN
    SELECT RAISE(ABORT, 'execution verification records are immutable');
END;
"""
'''

old_init = '''        _execute_schema_statements(conn, VERIFICATION_SCHEMA)

        columns = {
            row["name"]
            for row in conn.execute(
                "PRAGMA table_info(execution_verifications)"
            ).fetchall()
        }
        if "verifier_principal_id" not in columns:
            conn.execute(
                "ALTER TABLE execution_verifications "
                "ADD COLUMN verifier_principal_id TEXT"
            )
'''

new_init = '''        _execute_schema_statements(conn, VERIFICATION_TABLE_SCHEMA)

        columns = {
            row["name"]
            for row in conn.execute(
                "PRAGMA table_info(execution_verifications)"
            ).fetchall()
        }
        if "verifier_principal_id" not in columns:
            conn.execute(
                "ALTER TABLE execution_verifications "
                "ADD COLUMN verifier_principal_id TEXT"
            )

        _execute_schema_statements(conn, VERIFICATION_GUARD_SCHEMA)
'''

if source.count(old) != 1:
    raise SystemExit("ABORT: expected schema block was not found exactly once")

if source.count(old_init) != 1:
    raise SystemExit("ABORT: expected initialization block was not found exactly once")

updated = source.replace(old, new, 1).replace(old_init, new_init, 1)

compile(updated, str(path), "exec")
path.write_text(updated)

print("Updated Shadow execution_verification.py")
print("Python syntax: OK")
PY
