# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 3: Checking on the Shadow DB
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the behavior of the 2 verification INSERT triggers on the shadow DB
# Changes: none (tested within a transaction and rolled back at the end)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import uuid
from datetime import datetime, timezone

conn = sqlite3.connect("data/ai-defense-shadow.db")
conn.execute("PRAGMA foreign_keys = ON")

def uid():
    return str(uuid.uuid4())

try:
    conn.execute("BEGIN")
    run_id = uid()
    proposal_id = uid()
    execution_id = uid()
    now = datetime.now(timezone.utc).isoformat()

    conn.execute("""
        INSERT INTO analysis_runs (
            run_id, request_id, created_at, severity, confidence,
            summary, recommended_action, reasoning, evidence_count
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (run_id, uid(), now, "low", 0.5, "trigger test",
          "none", "rollback test", 0))

    conn.execute("""
        INSERT INTO action_proposals (
            proposal_id, run_id, action_type, target_ip,
            ttl_seconds, requires_human_approval, status, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    """, (proposal_id, run_id, "temporary_block_ip",
          "192.0.2.10", 60, 1, "approved", now))

    conn.execute("""
        INSERT INTO execution_records (
            execution_id, proposal_id, executor_id, action_type,
            target_ip, ttl_seconds, status, claimed_at,
            executor_principal_id
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (execution_id, proposal_id, "trigger-test-executor",
          "temporary_block_ip", "192.0.2.10", 60, "succeeded",
          now, "executor-principal"))

    base = (
        uid(), execution_id, "trigger-test-verifier",
        "verified", "manual", "test evidence", now
    )

    try:
        conn.execute("""
            INSERT INTO execution_verifications (
                verification_id, execution_id, verifier_id,
                result, evidence_type, reason, verified_at,
                verifier_principal_id, evidence_ref
            ) VALUES (?, ?, ?, ?, ?, ?, ?, NULL, ?)
        """, (*base, "test://evidence"))
        print("NULL_PRINCIPAL_TRIGGER=FAILED")
    except sqlite3.IntegrityError as exc:
        print("NULL_PRINCIPAL_TRIGGER=BLOCKED:", str(exc))

    try:
        conn.execute("""
            INSERT INTO execution_verifications (
                verification_id, execution_id, verifier_id,
                result, evidence_type, reason, verified_at,
                verifier_principal_id, evidence_ref
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (uid(), execution_id, "trigger-test-verifier",
              "verified", "unknown_type", "test evidence", now,
              "verifier-principal", "test://evidence"))
        print("INVALID_EVIDENCE_TYPE_TRIGGER=FAILED")
    except sqlite3.IntegrityError as exc:
        print("INVALID_EVIDENCE_TYPE_TRIGGER=BLOCKED:", str(exc))

finally:
    conn.rollback()
    print("TRANSACTION=ROLLED_BACK")
    conn.close()
PY
