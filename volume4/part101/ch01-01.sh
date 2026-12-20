# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 1: The Verification Table
# Section: 1.1 Creating the Table and Adding It to DB Initialization
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: /var/tmp/ai-defense-manager-shadow only
# Purpose: add an independent execution verification table and integrate it into DB initialization
# Changes: shadow Python source only. Production source, DB and services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

# Backup before changes
cp -a app/services/analysis_history.py \
  app/services/analysis_history.py.pre-verification

# Verification table initialization module
cat > app/services/execution_verification.py <<'PY'
import sqlite3


VERIFICATION_SCHEMA = """
CREATE TABLE IF NOT EXISTS execution_verifications (
    verification_id TEXT PRIMARY KEY,
    execution_id TEXT NOT NULL,
    verifier_id TEXT NOT NULL,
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
"""


def initialize_execution_verification_schema(
    conn: sqlite3.Connection,
) -> None:
    """Create append-only verification history schema."""
    conn.executescript(VERIFICATION_SCHEMA)
PY

# Integrate into DB initialization. Abort if the source is not as expected.
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

anchor = "    from app.services.execution_gateway import migrate_execution_schema\n"
replacement = (
    anchor
    + "    from app.services.execution_verification import "
      "initialize_execution_verification_schema\n"
)

if source.count(anchor) != 1:
    raise SystemExit("ABORT: import anchor is not unique")

source = source.replace(anchor, replacement, 1)

anchor2 = "        migrate_execution_schema(conn)\n"
replacement2 = (
    anchor2
    + "        initialize_execution_verification_schema(conn)\n"
)

if source.count(anchor2) != 1:
    raise SystemExit("ABORT: migration anchor is not unique")

source = source.replace(anchor2, replacement2, 1)
path.write_text(source)
print("PATCH_APPLIED")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification.py \
  app/services/analysis_history.py

echo
echo "===== PATCH SUMMARY ====="
grep -n -E 'execution_verification|migrate_execution_schema' \
  app/services/analysis_history.py
