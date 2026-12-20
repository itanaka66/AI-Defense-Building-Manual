# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 2: The Expiry Function
# Section: 2.2 Trying It with the Same Table Layout as Production
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
import sqlite3,tempfile,sys
from pathlib import Path
sys.path.insert(0,"/usr/local/libexec")
import firewall_authorization_db as m
src=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True)
schema=src.execute("SELECT sql FROM sqlite_master WHERE type=\"table\" AND name IN (\"operations\",\"audit_events\") ORDER BY CASE name WHEN \"operations\" THEN 1 ELSE 2 END").fetchall()
before=src.execute("SELECT status,COUNT(*) FROM operations GROUP BY status").fetchall()
src.close()
if len(schema)!=2 or any(not x[0] for x in schema): raise SystemExit("ABORT: schema unavailable")
with tempfile.TemporaryDirectory() as d:
    db=str(Path(d)/"schema-test.db")
    c=sqlite3.connect(db)
    c.execute("PRAGMA foreign_keys=ON")
    for (sql,) in schema: c.execute(sql)
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",("expired-test","203.0.113.8",1,99,"authorized","approval-test","audit-test","a"*64,"jti-test"))
    c.execute("INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",("future-test","203.0.113.9",1,101,"authorized","approval-test2","audit-test2","b"*64,"jti-test2"))
    c.commit(); c.close()
    old=m.DB_PATH; m.DB_PATH=db
    try:
        result=m.expire_authorized(100)
    finally: m.DB_PATH=old
    c=sqlite3.connect(db)
    rows=c.execute("SELECT operation_id,status FROM operations ORDER BY operation_id").fetchall()
    audits=c.execute("SELECT event_type,actor,details_json FROM audit_events").fetchall()
    c.close()
    print("EXPIRED_COUNT",result)
    print("ROWS",rows)
    print("AUDIT",audits)
    assert result==1 and rows==[("expired-test","expired"),("future-test","authorized")]
    assert len(audits)==1 and audits[0][0]=="authorization_expired"
print("PRODUCTION_SCHEMA_CLONE_TEST: PASS")
print("PRODUCTION_DB_STATUS_COUNTS_UNCHANGED",before)
'
