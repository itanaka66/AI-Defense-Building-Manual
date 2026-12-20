# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.3 Recovery After the Registration Commit Fails
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
import json, sqlite3, tempfile
from pathlib import Path
from contextlib import contextmanager
from unittest.mock import patch
from app.services import firewall_authorization_transport as t
from app.services.firewall_authorization_outbox import initialize_schema, enqueue_authorization

op="11111111-1111-4111-8111-111111111111"
ex="22222222-2222-4222-8222-222222222222"
digest="b"*64
jti="a"*64
token=json.dumps({"payload":{"token_expires_at":2000000000,"jti":jti},"signature":"test"},separators=(",",":"))
send_response=json.dumps({"ok":True,"action":"authorize","operation_id":op,"status":"authorized","expires_at":200,"request_digest":digest,"mutated":False},separators=(",",":"))
lookup_response=json.dumps({"ok":True,"action":"lookup","operation_id":op,"status":"authorized","expires_at":200,"request_digest":digest,"authorization_jti":jti,"mutated":False},separators=(",",":"))
fault={"enabled":False,"commits":0}

class FaultConnection(sqlite3.Connection):
    def commit(self):
        if fault["enabled"]:
            fault["commits"]+=1
            if fault["commits"]==2:
                raise sqlite3.OperationalError("injected registration commit failure")
        return super().commit()

with tempfile.TemporaryDirectory() as td:
    db=str(Path(td)/"recovery.sqlite")
    c=sqlite3.connect(db,factory=FaultConnection)
    c.row_factory=sqlite3.Row
    c.execute("PRAGMA foreign_keys=ON")
    c.execute("CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)")
    c.execute("INSERT INTO execution_records VALUES (?)",(ex,))
    c.commit()
    c.execute("BEGIN IMMEDIATE")
    initialize_schema(c)
    enqueue_authorization(c,operation_id=op,execution_id=ex,jti=jti,token=token,request_digest=digest,created_at="2026-12-13T00:00:00Z")
    c.commit()
    c.close()

    @contextmanager
    def connection():
        conn=sqlite3.connect(db,timeout=10,factory=FaultConnection)
        conn.row_factory=sqlite3.Row
        conn.execute("PRAGMA foreign_keys=ON")
        conn.execute("PRAGMA busy_timeout=10000")
        try:
            with conn:
                yield conn
        finally:
            if conn.in_transaction: conn.rollback()
            conn.close()

    sends=[0]
    lookups=[0]
    def fake_send(record):
        sends[0]+=1
        return send_response
    def fake_lookup(record):
        lookups[0]+=1
        return lookup_response

    fault["enabled"]=True
    with patch.object(t,"_connection",connection), \
         patch.object(t,"_send_record",fake_send), \
         patch.object(t,"_lookup_record",fake_lookup), \
         patch.object(t.time,"time",return_value=100):
        first=t.send_pending_authorizations()
        second=t.reconcile_unknown_authorizations()

    c=sqlite3.connect(db)
    row=c.execute("SELECT status,response_json,registered_at FROM firewall_authorization_outbox WHERE operation_id=?",(op,)).fetchone()
    print("SEND_RESULT",first)
    print("RECONCILE_RESULT",second)
    print("INJECTED_COMMIT_ATTEMPTS",fault["commits"])
    print("SEND_COUNT",sends[0])
    print("LOOKUP_COUNT",lookups[0])
    print("FINAL_STATUS",row[0])
    print("RESPONSE_PERSISTED",bool(row[1]))
    print("REGISTERED_AT_PERSISTED",bool(row[2]))
    c.close()
'
