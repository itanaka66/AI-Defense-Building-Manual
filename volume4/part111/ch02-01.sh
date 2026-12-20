# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 2: INSERT Triggers
# Section: 2.1 Trying Them on an In-Memory DB
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the behavior of the new INSERT constraint triggers on an independent DB
# Changes: none (in-memory DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

conn = sqlite3.connect(":memory:")
conn.execute("""
CREATE TABLE execution_verifications (
    verification_id TEXT PRIMARY KEY,
    verifier_principal_id TEXT,
    evidence_type TEXT NOT NULL
)
""")

conn.executescript("""
CREATE TRIGGER verify_principal_on_insert
BEFORE INSERT ON execution_verifications
WHEN NEW.verifier_principal_id IS NULL
  OR length(trim(NEW.verifier_principal_id)) = 0
BEGIN
    SELECT RAISE(ABORT, 'verifier principal is required');
END;

CREATE TRIGGER verify_evidence_type_on_insert
BEFORE INSERT ON execution_verifications
WHEN NEW.evidence_type NOT IN (
    'external_api', 'firewall_state', 'system_log',
    'mock_evidence', 'manual'
)
BEGIN
    SELECT RAISE(ABORT, 'unsupported evidence type');
END;
""")

def attempt(label, principal, evidence_type):
    try:
        conn.execute(
            "INSERT INTO execution_verifications VALUES (?, ?, ?)",
            (label, principal, evidence_type),
        )
        conn.commit()
        print(f"{label}=ACCEPTED")
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        print(f"{label}=REJECTED ({exc})")

attempt("NULL_PRINCIPAL", None, "manual")
attempt("INVALID_EVIDENCE", "principal-1", "unknown_type")
attempt("VALID_RECORD", "principal-1", "manual")

print("FINAL_ROW_COUNT=", conn.execute(
    "SELECT COUNT(*) FROM execution_verifications"
).fetchone()[0])

conn.close()
PY
