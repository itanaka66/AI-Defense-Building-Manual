# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 4: Saving the Principal ID in Verification Records
# Section: 4.1 Adding the Column
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow verification schema and shadow DB only
# Purpose: add the verifier_principal_id column and migration
# Changes: 1 shadow source file, shadow DB. Production is not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/services/execution_verification.py \
  app/services/execution_verification.py.pre-principal-id

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import sqlite3

path = Path("app/services/execution_verification.py")
source = path.read_text()

old = '''    verifier_id TEXT NOT NULL,
    result TEXT NOT NULL CHECK (
'''
new = '''    verifier_id TEXT NOT NULL,
    verifier_principal_id TEXT,
    result TEXT NOT NULL CHECK (
'''

if source.count(old) != 1:
    raise SystemExit("VERIFICATION_SCHEMA_INSERT_POINT_NOT_UNIQUE")

old_func = '''    """Create append-only verification history schema."""
    conn.executescript(VERIFICATION_SCHEMA)
'''
new_func = '''    """Create append-only verification history schema."""
    conn.executescript(VERIFICATION_SCHEMA)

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

if source.count(old_func) != 1:
    raise SystemExit("VERIFICATION_SCHEMA_INIT_NOT_UNIQUE")

source = source.replace(old, new, 1).replace(old_func, new_func, 1)
path.write_text(source)
print("VERIFICATION_SCHEMA_SOURCE_UPDATED")

db = "/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"
conn = sqlite3.connect(db, timeout=5.0)
conn.row_factory = sqlite3.Row
try:
    from app.services.execution_verification import (
        initialize_execution_verification_schema,
    )
    initialize_execution_verification_schema(conn)
    conn.commit()

    columns = {
        row["name"]
        for row in conn.execute(
            "PRAGMA table_info(execution_verifications)"
        ).fetchall()
    }
    if "verifier_principal_id" not in columns:
        raise SystemExit("PRINCIPAL_COLUMN_MISSING")

    count = conn.execute(
        "SELECT COUNT(*) FROM execution_verifications"
    ).fetchone()[0]
    print("PRINCIPAL_COLUMN_PRESENT=True")
    print("EXISTING_VERIFICATION_ROWS=", count)
finally:
    conn.close()
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification.py

echo "SCHEMA_MIGRATION=PASS"
