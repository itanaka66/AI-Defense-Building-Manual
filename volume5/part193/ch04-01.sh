# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 4: Testing with the Whole Executor
# Section: 4.1 First Request, Resend and Conflicts
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 -c '
import os,sys,json,sqlite3,tempfile,shutil,subprocess,time,uuid
from pathlib import Path

src=Path("/usr/local/libexec")
with tempfile.TemporaryDirectory(prefix="fw-claim-integration-") as td:
    d=Path(td)
    for name in ("firewall-executor","firewall_authorization.py"):
        shutil.copy2(src/name,d/name)
    dbsrc=(src/"firewall_authorization_db.py").read_text()
    dbsrc=dbsrc.replace(
        "DB_PATH = \"/var/lib/firewall-executor/state.db\"",
        "DB_PATH = "+repr(str(d/"test.db"))
    )
    assert "DB_PATH = \"/var/lib/firewall-executor/state.db\"" not in dbsrc
    (d/"firewall_authorization_db.py").write_text(dbsrc)
    os.chmod(d/"firewall_authorization_db.py",0o600)

    db=d/"test.db"
    c=sqlite3.connect(db)
    c.executescript("""
    PRAGMA foreign_keys=ON;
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
    now=int(time.time())
    op1,op2=str(uuid.uuid4()),str(uuid.uuid4())
    cl1,cl2=str(uuid.uuid4()),str(uuid.uuid4())
    dg1,dg2="a"*64,"b"*64
    for oid,digest,jti in ((op1,dg1,"test-jti-1"),(op2,dg2,"test-jti-2")):
        c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
          (oid,"203.0.113.10",now,now+600,"authorized","approval","audit",digest,jti))
    c.commit()
    c.close()

    def invoke(payload):
        r=subprocess.run(
          [sys.executable,str(d/"firewall-executor")],
          input=json.dumps(payload,separators=(",",":")),
          text=True,capture_output=True,timeout=10,cwd=td
        )
        try:
            body=json.loads(r.stdout)
        except Exception:
            raise AssertionError(("invalid_executor_output",r.returncode,r.stdout,r.stderr))
        return r.returncode,body

    base={"action":"claim","operation_id":op1,"request_digest":dg1,"claim_id":cl1}
    rc,first=invoke(base)
    assert rc==0 and first.get("ok") is True,("initial_claim",rc,first)
    assert first.get("firewall_mutated") is False
    assert first.get("lease_expires_at")-first.get("claimed_at")==30
    print("initial_claim: PASS")

    rc,replay=invoke(base)
    assert rc==0 and replay==first,("same_claim_replay",rc,replay,first)
    print("same_claim_replay: PASS")

    rc,conflict=invoke({**base,"claim_id":cl2})
    assert rc==2 and conflict.get("error")=="execution_claim_conflict",("claim_conflict",rc,conflict)
    print("different_claim_conflict: PASS")

    rc,cross=invoke({"action":"claim","operation_id":op2,"request_digest":dg2,"claim_id":cl1})
    assert rc==2 and cross.get("error")=="execution_claim_conflict",("cross_operation_conflict",rc,cross)
    print("cross_operation_conflict: PASS")

    c=sqlite3.connect(db)
    c.execute("UPDATE execution_claims SET lease_expires_at=claimed_at WHERE operation_id=?",(op1,))
    c.commit()
    c.close()
    rc,expired=invoke(base)
    assert rc==4 and expired.get("error")=="recovery_required",("expired_replay",rc,expired)
    print("expired_replay_recovery_required: PASS")

    rc,extra=invoke({**base,"lease_seconds":30})
    assert rc==2 and extra.get("error")=="unexpected_fields",("client_lease_rejected",rc,extra)
    print("client_lease_rejected: PASS")

    c=sqlite3.connect(db)
    claims=c.execute("SELECT COUNT(*) FROM execution_claims").fetchone()[0]
    audits=c.execute("SELECT COUNT(*) FROM audit_events WHERE event_type=\"execution_claimed\"").fetchone()[0]
    integrity=c.execute("PRAGMA integrity_check").fetchone()[0]
    c.close()
    assert claims==1 and audits==1 and integrity=="ok",(claims,audits,integrity)
    print("claim_rows:",claims)
    print("claim_audit_rows:",audits)
    print("integrity:",integrity)
    print("firewall_mutated: NO")
    print("production_db_touched: NO")
    print("production_sources_modified_by_test: NO")
'
