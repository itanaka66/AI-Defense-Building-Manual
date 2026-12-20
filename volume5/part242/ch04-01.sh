# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 4: Cleaning Up
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 - <<'PY'
import sqlite3

db = "/var/lib/firewall-executor-test/data/state.db"
op = "65e11dc3-3251-497a-b59b-515a6f97ceef"
claim = "46e63269-8f00-4dd7-970c-8861eac2f104"
digest = "7dbe2baaec7c25d0757530224186c7f6f15724ff6d7de4aeb13f0f158a516222"

c = sqlite3.connect(db, timeout=5, isolation_level=None)
try:
    c.execute("PRAGMA foreign_keys=ON")
    c.execute("PRAGMA busy_timeout=5000")
    c.execute("BEGIN IMMEDIATE")

    rows = c.execute(
        "SELECT operation_id, request_digest FROM operations WHERE operation_id=?",
        (op,),
    ).fetchall()
    claims = c.execute(
        "SELECT operation_id, claim_id, request_digest FROM execution_claims WHERE operation_id=?",
        (op,),
    ).fetchall()
    audits = c.execute(
        "SELECT COUNT(*) FROM audit_events WHERE operation_id=?",
        (op,),
    ).fetchone()[0]

    if len(rows) != 1 or rows[0][1] != digest:
        raise RuntimeError("operation_identity_mismatch")
    if len(claims) != 1 or claims[0][1] != claim or claims[0][2] != digest:
        raise RuntimeError("claim_identity_mismatch")
    if audits != 0:
        raise RuntimeError("audit_events_exist_abort")

    deleted_claims = c.execute(
        "DELETE FROM execution_claims WHERE operation_id=? AND claim_id=? AND request_digest=?",
        (op, claim, digest),
    ).rowcount
    deleted_operations = c.execute(
        "DELETE FROM operations WHERE operation_id=? AND request_digest=?",
        (op, digest),
    ).rowcount

    if deleted_claims != 1 or deleted_operations != 1:
        raise RuntimeError("unexpected_delete_count")

    c.execute("COMMIT")
    print("TEST_FIXTURE_CLEANUP_PASS")
    print("deleted_execution_claims=", deleted_claims)
    print("deleted_operations=", deleted_operations)
    print("deleted_audit_events=0")
except Exception:
    if c.in_transaction:
        c.execute("ROLLBACK")
    raise
finally:
    c.close()
PY
