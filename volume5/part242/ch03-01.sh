# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 3: Running the Test Executor
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import sqlite3
import time
import uuid
import hashlib

db = "/var/lib/firewall-executor-test/data/state.db"
now = int(time.time())
operation_id = str(uuid.uuid4())
claim_id = str(uuid.uuid4())
jti = str(uuid.uuid4())
digest = hashlib.sha256(
    ("isolated-inspect-test:" + operation_id).encode()
).hexdigest()

c = sqlite3.connect(db, timeout=5, isolation_level=None)
try:
    c.execute("PRAGMA foreign_keys=ON")
    c.execute("PRAGMA busy_timeout=5000")
    c.execute("BEGIN IMMEDIATE")
    c.execute(
        """INSERT INTO operations (
            operation_id, ip, created_at, expires_at, status,
            approval_id, audit_id, request_digest, authorization_jti
        ) VALUES (?, ?, ?, ?, 'authorized', ?, ?, ?, ?)""",
        (
            operation_id, "8.8.8.8", now, now + 300,
            "isolated-inspect-test-approval",
            "isolated-inspect-test-audit",
            digest, jti,
        ),
    )
    c.execute(
        """INSERT INTO execution_claims (
            operation_id, claim_id, request_digest,
            claimed_at, lease_expires_at
        ) VALUES (?, ?, ?, ?, ?)""",
        (operation_id, claim_id, digest, now, now + 120),
    )
    c.execute("COMMIT")
    print("TEST_FIXTURE_INSERTED")
    print("operation_id=" + operation_id)
    print("request_digest=" + digest)
    print("claim_id=" + claim_id)
    print("nonce=" + hashlib.sha256(
        ("isolated-inspect-nonce:" + operation_id).encode()
    ).hexdigest())
except Exception:
    if c.in_transaction:
        c.execute("ROLLBACK")
    raise
finally:
    c.close()
PY
