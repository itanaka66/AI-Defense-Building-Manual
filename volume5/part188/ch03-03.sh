# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 3: Looking Up the Right to Execute
# Section: 3.3 Checking with a Temporary DB
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c '
import os, sys, sqlite3, tempfile
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization_db as db

fd, path = tempfile.mkstemp(prefix="claim-lookup-test-", suffix=".db")
os.close(fd)
original = db.DB_PATH
try:
    db.DB_PATH = path
    c = sqlite3.connect(path)
    c.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL,
        created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL,
        status TEXT NOT NULL, approval_id TEXT NOT NULL,
        audit_id TEXT NOT NULL, request_digest TEXT NOT NULL,
        authorization_jti TEXT NOT NULL
    );
    CREATE TABLE execution_claims (
        operation_id TEXT PRIMARY KEY, claim_id TEXT NOT NULL UNIQUE,
        request_digest TEXT NOT NULL, claimed_at INTEGER NOT NULL,
        lease_expires_at INTEGER NOT NULL
    );
    """)
    op1 = "00000000-0000-4000-8000-000000000001"
    op2 = "00000000-0000-4000-8000-000000000002"
    digest = "a" * 64
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
              (op1, "198.51.100.10", 100, 500, "authorized", "ap", "au", digest, "j1"))
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
              (op2, "198.51.100.11", 100, 500, "authorized", "ap", "au", "b" * 64, "j2"))
    c.execute("INSERT INTO execution_claims VALUES (?,?,?,?,?)",
              (op1, "00000000-0000-4000-8000-000000000003", digest, 120, 150))
    c.commit()
    c.close()

    found = db.lookup_execution_claim(op1, digest)
    assert found["claim"]["lease_expires_at"] == 150
    assert found["ip"] == "198.51.100.10"
    print("matching_claim_lookup=PASS")

    assert db.lookup_execution_claim(op1, "c" * 64) is None
    print("digest_mismatch_rejected=PASS")

    empty = db.lookup_execution_claim(op2, "b" * 64)
    assert empty["claim"] is None
    print("authorization_without_claim=PASS")
finally:
    db.DB_PATH = original
    os.unlink(path)
'
