# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 1: The Verification Table
# Section: 1.4 Constraint Tests
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root (Python processing as ai-defense)
# Target: shadow source + in-memory DB
# Purpose: test the append-only nature and DB constraints of the verification history
# Changes: none (no writes to a persistent DB)

set -e
cd /var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$PWD" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from app.services.execution_verification import (
    initialize_execution_verification_schema,
)

conn = sqlite3.connect(":memory:")
conn.execute("PRAGMA foreign_keys = ON")

conn.executescript("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY
);
INSERT INTO execution_records VALUES ('exec-test-001');
""")

initialize_execution_verification_schema(conn)

base = (
    "ver-001", "exec-test-001", "independent-verifier",
    "verified", "mock_evidence", "evidence://test-001",
    None, "Synthetic verification test", "2026-11-28T12:00:00Z"
)

conn.execute("""
INSERT INTO execution_verifications (
    verification_id, execution_id, verifier_id, result,
    evidence_type, evidence_ref, evidence_sha256, reason, verified_at
) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
""", base)
print("INSERT_VALID: PASS")

for label, sql in [
    ("UPDATE_BLOCKED",
     "UPDATE execution_verifications SET reason='tampered' WHERE verification_id='ver-001'"),
    ("DELETE_BLOCKED",
     "DELETE FROM execution_verifications WHERE verification_id='ver-001'"),
]:
    try:
        conn.execute(sql)
        print(label + ": FAIL")
    except sqlite3.IntegrityError as exc:
        print(label + ": PASS", str(exc))

for label, values in [
    ("INVALID_RESULT_BLOCKED",
     ("ver-002", "exec-test-001", "verifier", "unknown",
      "mock", "evidence://2", None, "test", "2026-11-28T12:00:00Z")),
    ("MISSING_EVIDENCE_BLOCKED",
     ("ver-003", "exec-test-001", "verifier", "verified",
      "mock", None, None, "test", "2026-11-28T12:00:00Z")),
]:
    try:
        conn.execute("""
        INSERT INTO execution_verifications (
            verification_id, execution_id, verifier_id, result,
            evidence_type, evidence_ref, evidence_sha256, reason, verified_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, values)
        print(label + ": FAIL")
    except sqlite3.IntegrityError as exc:
        print(label + ": PASS", str(exc))

print("FINAL_ROW_COUNT:", conn.execute(
    "SELECT COUNT(*) FROM execution_verifications"
).fetchone()[0])
print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
conn.close()
PY
