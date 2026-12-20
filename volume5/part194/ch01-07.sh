# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.4 Testing Registration
# Run on: VM 230
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
import sqlite3
import uuid
from app.services.firewall_claim_outbox import initialize_schema, enqueue_claim, FirewallClaimOutboxError
c=sqlite3.connect(":memory:")
c.row_factory=sqlite3.Row
c.execute("PRAGMA foreign_keys=ON")
c.execute("CREATE TABLE firewall_authorization_outbox (operation_id TEXT PRIMARY KEY, request_digest TEXT NOT NULL, status TEXT NOT NULL)")
c.commit()
c.execute("BEGIN IMMEDIATE")
initialize_schema(c)
op=str(uuid.uuid4())
claim=str(uuid.uuid4())
digest="a"*64
created="2026-12-15T22:40:00+09:00"
c.execute("INSERT INTO firewall_authorization_outbox VALUES (?, ?, ?)",(op,digest,"registered"))
first=enqueue_claim(c,operation_id=op,request_digest=digest,claim_id=claim,created_at=created)
replay=enqueue_claim(c,operation_id=op,request_digest=digest,claim_id=claim,created_at=created)
assert first == replay and first["status"] == "pending"
print("initial_claim: PASS")
print("same_claim_idempotent: PASS")
try:
    enqueue_claim(c,operation_id=op,request_digest=digest,claim_id=str(uuid.uuid4()),created_at=created)
except FirewallClaimOutboxError:
    print("different_claim_conflict: PASS")
else:
    raise SystemExit("FAIL: different claim accepted")
try:
    enqueue_claim(c,operation_id=str(uuid.uuid4()),request_digest=digest,claim_id=str(uuid.uuid4()),created_at=created)
except FirewallClaimOutboxError:
    print("unregistered_authorization_rejected: PASS")
else:
    raise SystemExit("FAIL: unregistered authorization accepted")
print("claim_rows:", c.execute("SELECT count(*) FROM firewall_claim_outbox").fetchone()[0])
print("integrity:", c.execute("PRAGMA integrity_check").fetchone()[0])
c.rollback()
'
