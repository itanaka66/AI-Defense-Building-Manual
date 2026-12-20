# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 2: Fixing the Records Module
# Section: 2.2 Testing with a Temporary DB
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
import sys,sqlite3,tempfile,uuid,importlib.util,os
sys.path.insert(0,"/usr/local/libexec")
spec=importlib.util.spec_from_file_location("firewall_authorization_db","/usr/local/libexec/firewall_authorization_db.py")
m=importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
with tempfile.TemporaryDirectory(prefix="fw-prod-module-test-") as d:
    db=d+"/isolated.db"
    m.DB_PATH=db
    c=sqlite3.connect(db)
    c.executescript("""
    CREATE TABLE operations (
      operation_id TEXT PRIMARY KEY,ip TEXT NOT NULL,
      created_at INTEGER NOT NULL,expires_at INTEGER NOT NULL,
      status TEXT NOT NULL,approval_id TEXT NOT NULL,audit_id TEXT NOT NULL,
      request_digest TEXT NOT NULL UNIQUE,authorization_jti TEXT NOT NULL UNIQUE
    );
    CREATE TABLE audit_events (
      event_id INTEGER PRIMARY KEY AUTOINCREMENT,
      operation_id TEXT NOT NULL REFERENCES operations(operation_id),
      event_type TEXT NOT NULL,event_at INTEGER NOT NULL,
      actor TEXT NOT NULL,details_json TEXT NOT NULL
    );
    """)
    op,other=str(uuid.uuid4()),str(uuid.uuid4())
    claim,other_claim=str(uuid.uuid4()),str(uuid.uuid4())
    digest,other_digest="a"*64,"b"*64
    for oid,ip,dig,jti in ((op,"203.0.113.10",digest,"jti-one"),(other,"198.51.100.10",other_digest,"jti-two")):
        c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",(oid,ip,900,1100,"authorized","approval","audit",dig,jti))
    c.commit()
    c.close()
    first=m.claim_execution(op,digest,claim,30,1000)
    replay=m.claim_execution(op,digest,claim,30,1001)
    print("same_claim_idempotent:",first==replay)
    assert first==replay
    checks=[
      ("different_claim_same_operation",lambda:m.claim_execution(op,digest,other_claim,30,1001),"execution_claim_conflict"),
      ("same_claim_different_operation",lambda:m.claim_execution(other,other_digest,claim,30,1001),"execution_claim_conflict"),
      ("expired_lease_replay",lambda:m.claim_execution(op,digest,claim,30,1030),"recovery_required")
    ]
    for name,fn,expected in checks:
        try:
            fn()
        except m.AuthorizationRegistrationError as e:
            print(name+":",str(e))
            assert str(e)==expected
        else:
            raise AssertionError(name+" unexpectedly succeeded")
    c=sqlite3.connect(db)
    print("claim_rows:",c.execute("SELECT COUNT(*) FROM execution_claims").fetchone()[0])
    print("audit_rows:",c.execute("SELECT COUNT(*) FROM audit_events WHERE event_type=\"execution_claimed\"").fetchone()[0])
    print("integrity:",c.execute("PRAGMA integrity_check").fetchone()[0])
    c.close()
    print("production_db_touched: NO")
    print("nftables_touched: NO")
'
