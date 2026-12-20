# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 243 — Chapter 3: Checking with Real Time
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import sqlite3
import time
import uuid
import secrets

p = "/var/lib/firewall-executor-test/data/state.db"
operation_id = str(uuid.uuid4())
claim_id = str(uuid.uuid4())
approval_id = str(uuid.uuid4())
audit_id = str(uuid.uuid4())
authorization_jti = str(uuid.uuid4())
request_digest = secrets.token_hex(32)
nonce = secrets.token_hex(32)
now = int(time.time())

c = sqlite3.connect(p, timeout=5)
try:
    c.execute("PRAGMA foreign_keys=ON")
    c.execute("BEGIN IMMEDIATE")
    c.execute(
        """INSERT INTO operations
        (operation_id, ip, created_at, expires_at, status,
         approval_id, audit_id, request_digest, authorization_jti)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)""",
        (operation_id, "8.8.8.8", now, now + 900, "authorized",
         approval_id, audit_id, request_digest, authorization_jti),
    )
    c.execute(
        """INSERT INTO execution_claims
        (operation_id, claim_id, request_digest, claimed_at, lease_expires_at)
        VALUES (?, ?, ?, ?, ?)""",
        (operation_id, claim_id, request_digest, now, now + 600),
    )
    c.commit()
    print("FRESHNESS_FIXTURE_CREATED")
    print("operation_id=" + operation_id)
    print("claim_id=" + claim_id)
    print("request_digest=" + request_digest)
    print("nonce=" + nonce)
    print("ip=8.8.8.8")
    print("operation_expires_at=" + str(now + 900))
    print("claim_lease_expires_at=" + str(now + 600))
except Exception:
    c.rollback()
    raise
finally:
    c.close()
PY
