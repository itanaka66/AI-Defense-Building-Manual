# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 111 — Chapter 3: Checking on the Shadow DB
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm in practice on the shadow DB that UPDATE and DELETE of verification records are rejected
# Changes: none (test data is created within a transaction and rolled back at the end)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import uuid
from datetime import datetime, timezone

conn = sqlite3.connect("data/ai-defense-shadow.db")
conn.execute("PRAGMA foreign_keys = ON")

uid = lambda: str(uuid.uuid4())
now = datetime.now(timezone.utc).isoformat()

try:
    conn.execute("BEGIN")
    run_id, proposal_id, execution_id = uid(), uid(), uid()

    conn.execute("""
        INSERT INTO analysis_runs (
            run_id, request_id, created_at, severity, confidence,
            summary, recommended_action, reasoning, evidence_count
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (run_id, uid(), now, "low", 0.5, "immutability test",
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
    """, (execution_id, proposal_id, "immutability-test",
          "temporary_block_ip", "192.0.2.10", 60, "failed",
          now, "executor-principal"))

    verification_id = uid()
    conn.execute("""
        INSERT INTO execution_verifications (
            verification_id, execution_id, verifier_id, result,
            evidence_type, reason, verified_at,
            verifier_principal_id, evidence_ref
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (verification_id, execution_id, "test-verifier",
          "verified", "manual", "immutability test", now,
          "different-verifier-principal", "test://evidence"))

    print("TEST_VERIFICATION_INSERT=OK")

    for operation, sql, params in (
        ("UPDATE", """
            UPDATE execution_verifications
            SET reason = 'tampered'
            WHERE verification_id = ?
        """, (verification_id,)),
        ("DELETE", """
            DELETE FROM execution_verifications
            WHERE verification_id = ?
        """, (verification_id,)),
    ):
        try:
            conn.execute(sql, params)
            print(f"{operation}_TRIGGER=FAILED")
        except sqlite3.IntegrityError as exc:
            print(f"{operation}_TRIGGER=BLOCKED:", str(exc))

finally:
    conn.rollback()
    print("TRANSACTION=ROLLED_BACK")
    conn.close()
PY
