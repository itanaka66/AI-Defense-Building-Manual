# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 1: Confirming the Missing Constraints
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check verifier and evidence type constraints by direct DB operations
# Changes: none (in-memory DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")
conn.execute("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY
)
""")
initialize_execution_verification_schema(conn)
conn.execute("INSERT INTO execution_records VALUES ('exec-1')")

def attempt(label, principal, evidence_type):
    try:
        conn.execute("""
            INSERT INTO execution_verifications (
                verification_id, execution_id, verifier_id,
                verifier_principal_id, result, evidence_type,
                evidence_ref, reason, verified_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            label, "exec-1", "verifier", principal,
            "verified", evidence_type, "evidence-ref",
            "constraint probe", "2026-01-01T00:00:00Z",
        ))
        conn.commit()
        print(f"{label}=ACCEPTED")
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        print(f"{label}=REJECTED ({exc})")

attempt("NULL_VERIFIER_PRINCIPAL", None, "manual")
attempt("INVALID_EVIDENCE_TYPE", "principal-1", "unknown_type")

conn.close()
PY
