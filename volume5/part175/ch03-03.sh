# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 3: Adding expire to the Executor
# Section: 3.2 Trying It with a Temporary DB
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c '
import sqlite3,tempfile,subprocess,sys,json,os
from pathlib import Path
src=Path("/usr/local/libexec")
dbsrc=(src/"firewall_authorization_db.py").read_text()
exesrc=(src/"firewall-executor").read_text()
authsrc=(src/"firewall_authorization.py").read_text()
prod=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True)
schema=prod.execute("SELECT sql FROM sqlite_master WHERE type=\"table\" AND name IN (\"operations\",\"audit_events\") ORDER BY CASE name WHEN \"operations\" THEN 1 ELSE 2 END").fetchall()
prod.close()
if len(schema)!=2: raise SystemExit("ABORT: production schema unavailable")
with tempfile.TemporaryDirectory() as td:
    d=Path(td); db=d/"test.db"
    patched=dbsrc.replace("DB_PATH = \"/var/lib/firewall-executor/state.db\"","DB_PATH = "+repr(str(db)))
    if patched==dbsrc: raise SystemExit("ABORT: DB path patch failed")
    (d/"firewall_authorization_db.py").write_text(patched)
    (d/"firewall_authorization.py").write_text(authsrc)
    (d/"firewall-executor").write_text(exesrc)
    c=sqlite3.connect(db); c.execute("PRAGMA foreign_keys=ON")
    for (sql,) in schema: c.execute(sql)
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",("expired-test","203.0.113.8",1,99,"authorized","approval-test","audit-test","a"*64,"jti-test"))
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",("future-test","203.0.113.9",1,9999999999,"authorized","approval-test2","audit-test2","b"*64,"jti-test2"))
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",("active-test","203.0.113.10",1,99,"active","approval-test3","audit-test3","c"*64,"jti-test3"))
    c.commit(); c.close()
    env=dict(os.environ); env["PYTHONDONTWRITEBYTECODE"]="1"
    def run(payload):
        return subprocess.run([sys.executable,str(d/"firewall-executor")],input=json.dumps(payload),text=True,capture_output=True,env=env)
    r=run({"action":"expire"})
    print("EXPIRE_EXIT",r.returncode,"OUTPUT",r.stdout.strip())
    if r.returncode!=0: print("STDERR",r.stderr)
    assert r.returncode==0
    out=json.loads(r.stdout)
    assert out["ok"] is True and out["expired_count"]==1
    assert out["database_mutated"] is True and out["firewall_mutated"] is False
    r2=run({"action":"expire"})
    print("EMPTY_QUEUE_EXIT",r2.returncode,"OUTPUT",r2.stdout.strip())
    assert r2.returncode==0 and json.loads(r2.stdout)["expired_count"]==0
    r3=run({"action":"expire","extra":1})
    print("EXTRA_FIELD_EXIT",r3.returncode,"OUTPUT",r3.stdout.strip())
    assert r3.returncode==2 and json.loads(r3.stdout)["error"]=="unexpected_fields"
    c=sqlite3.connect(db)
    rows=c.execute("SELECT operation_id,status FROM operations ORDER BY operation_id").fetchall()
    audits=c.execute("SELECT event_type,actor FROM audit_events").fetchall()
    c.close()
    print("ROWS",rows); print("AUDIT",audits)
    assert rows==[("active-test","active"),("expired-test","expired"),("future-test","authorized")]
    assert audits==[("authorization_expired","firewall-authorization-lifecycle")]
    print("EXECUTOR_EXPIRE_TEMP_DB_TEST: PASS")
print("FILE_MODES")
for p in (src/"firewall-executor",src/"firewall-executor.pre-expire-action",src/"firewall_authorization_db.py"):
    st=p.stat(); print(oct(st.st_mode & 0o777),st.st_uid,st.st_gid,p)
'
