# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 2: The Verification Service
# Section: 2.3 Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (Python processing as ai-defense)
# Target: shadow source + in-memory DB
# Purpose: verify normal cases, error cases and audit records after the commit fix
# Changes: none (no writes to a persistent DB)

set -e
cd /var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env PYTHONPATH="$PWD" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from uuid import uuid4

from app.services.execution_verification import initialize_execution_verification_schema
from app.services.execution_verification_service import record_execution_verification
from app.services.execution_gateway import ExecutionConflictError, ExecutionIntegrityError

conn = sqlite3.connect(":memory:")
conn.row_factory = sqlite3.Row
conn.execute("PRAGMA foreign_keys = ON")
conn.executescript("""
CREATE TABLE execution_records (
    execution_id TEXT PRIMARY KEY,
    executor_id TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE audit_logs (
    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
    occurred_at TEXT NOT NULL,
    actor TEXT NOT NULL,
    action TEXT NOT NULL,
    target_type TEXT NOT NULL,
    target_id TEXT NOT NULL,
    reason TEXT
);
""")
initialize_execution_verification_schema(conn)

execution_id = str(uuid4())
conn.execute(
    "INSERT INTO execution_records VALUES (?, ?, ?)",
    (execution_id, "executor-A", "succeeded"),
)
conn.commit()

valid = dict(
    verifier_id="verifier-B",
    result="verified",
    evidence_type="mock_evidence",
    reason="Synthetic independent verification",
    evidence_ref="mock://evidence/001",
)

record = record_execution_verification(conn, execution_id, **valid)
print("VALID_VERIFICATION:", record["result"] == "verified")
print("COMMIT_COMPLETED:", not conn.in_transaction)
print("VERIFICATION_ID_PRESENT:", bool(record["verification_id"]))
print("EXECUTION_STATUS_UNCHANGED:", conn.execute(
    "SELECT status FROM execution_records WHERE execution_id=?",
    (execution_id,),
).fetchone()["status"] == "succeeded")

audit = conn.execute(
    "SELECT actor, action, reason FROM audit_logs"
).fetchone()
print("AUDIT_ACTOR:", audit["actor"])
print("AUDIT_ACTION:", audit["action"])
print("AUDIT_REASON_PRESENT:", bool(audit["reason"]))

def expect_rejection(label, expected, **kwargs):
    try:
        record_execution_verification(conn, execution_id, **kwargs)
        print(label + ": FAIL (accepted)")
    except expected as exc:
        print(label + ": PASS", type(exc).__name__)
    except Exception as exc:
        print(label + ": ERROR", type(exc).__name__, str(exc))
    print(label + "_NO_OPEN_TRANSACTION:", not conn.in_transaction)

expect_rejection(
    "SELF_VERIFICATION_REJECTED", ExecutionIntegrityError,
    verifier_id="executor-A", result="verified",
    evidence_type="mock_evidence", reason="Self verification",
    evidence_ref="mock://self",
)
expect_rejection(
    "INVALID_HASH_REJECTED", ExecutionIntegrityError,
    verifier_id="verifier-C", result="verified",
    evidence_type="mock_evidence", reason="Bad hash",
    evidence_sha256="not-a-hash",
)
expect_rejection(
    "INVALID_RESULT_REJECTED", ExecutionIntegrityError,
    verifier_id="verifier-C", result="success",
    evidence_type="mock_evidence", reason="Bad result",
    evidence_ref="mock://bad-result",
)

conn.execute(
    "UPDATE execution_records SET status='executing' WHERE execution_id=?",
    (execution_id,),
)
conn.commit()

expect_rejection(
    "EXECUTING_STATE_REJECTED", ExecutionConflictError,
    verifier_id="verifier-C", result="verified",
    evidence_type="mock_evidence", reason="Must not verify executing",
    evidence_ref="mock://executing",
)

print("VERIFICATION_ROWS:", conn.execute(
    "SELECT COUNT(*) FROM execution_verifications"
).fetchone()[0])
print("AUDIT_ROWS:", conn.execute(
    "SELECT COUNT(*) FROM audit_logs"
).fetchone()[0])
print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
conn.close()
PY
