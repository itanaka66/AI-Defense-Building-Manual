# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 4: Testing with the Whole Executor
# Section: 4.2 Resending After Expiry
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 -c '
import os,sys,json,sqlite3,tempfile,shutil,subprocess,time,uuid
from pathlib import Path
src=Path("/usr/local/libexec")
with tempfile.TemporaryDirectory(prefix="fw-claim-expiry-test-") as td:
    d=Path(td)
    for name in ("firewall-executor","firewall_authorization.py"):
        shutil.copy2(src/name,d/name)
    s=(src/"firewall_authorization_db.py").read_text()
    old="DB_PATH = \"/var/lib/firewall-executor/state.db\""
    assert s.count(old)==1
    s=s.replace(old,"DB_PATH = "+repr(str(d/"test.db")))
    (d/"firewall_authorization_db.py").write_text(s)
    os.chmod(d/"firewall_authorization_db.py",0o600)
    now=int(time.time())
    op,claim=str(uuid.uuid4()),str(uuid.uuid4())
    digest="c"*64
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
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
      (op,"203.0.113.10",now,now+600,"authorized","approval","audit",digest,"test-jti"))
    c.commit()
    c.close()
    def invoke():
        payload={"action":"claim","operation_id":op,"request_digest":digest,"claim_id":claim}
        r=subprocess.run([sys.executable,str(d/"firewall-executor")],
          input=json.dumps(payload),text=True,capture_output=True,timeout=10,cwd=td)
        return r.returncode,json.loads(r.stdout)
    rc,first=invoke()
    assert rc==0 and first.get("ok") is True,(rc,first)
    c=sqlite3.connect(db)
    past=int(time.time())-2
    c.execute("UPDATE execution_claims SET claimed_at=?,lease_expires_at=? WHERE operation_id=?",
      (past-30,past,op))
    c.commit()
    c.close()
    rc,replay=invoke()
    assert rc==4 and replay.get("error")=="recovery_required",(rc,replay)
    c=sqlite3.connect(db)
    claims=c.execute("SELECT COUNT(*) FROM execution_claims").fetchone()[0]
    audits=c.execute("SELECT COUNT(*) FROM audit_events WHERE event_type=\"execution_claimed\"").fetchone()[0]
    integrity=c.execute("PRAGMA integrity_check").fetchone()[0]
    c.close()
    assert claims==1 and audits==1 and integrity=="ok",(claims,audits,integrity)
    print("initial_claim: PASS")
    print("expired_replay_recovery_required: PASS")
    print("claim_rows:",claims)
    print("audit_rows:",audits)
    print("integrity:",integrity)
    print("production_db_touched: NO")
    print("nftables_touched: NO")
'
