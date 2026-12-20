# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.2 Two Send Workers
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
import json, sqlite3, tempfile, threading
from pathlib import Path
from contextlib import contextmanager
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
from app.services import firewall_authorization_transport as t
from app.services.firewall_authorization_outbox import initialize_schema, enqueue_authorization

op="11111111-1111-4111-8111-111111111111"
ex="22222222-2222-4222-8222-222222222222"
digest="b"*64
token=json.dumps({"payload":{"token_expires_at":2000000000},"signature":"test-signature"},separators=(",",":"))
response=json.dumps({"ok":True,"action":"authorize","operation_id":op,"status":"authorized","expires_at":1797033900,"request_digest":digest,"mutated":False},separators=(",",":"))
barrier=threading.Barrier(2)
send_lock=threading.Lock()
send_count=[0]

with tempfile.TemporaryDirectory() as td:
    db=str(Path(td)/"race.sqlite")
    c=sqlite3.connect(db)
    c.row_factory=sqlite3.Row
    c.execute("PRAGMA foreign_keys=ON")
    c.execute("CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)")
    c.execute("INSERT INTO execution_records VALUES (?)",(ex,))
    c.commit()
    c.execute("BEGIN IMMEDIATE")
    initialize_schema(c)
    enqueue_authorization(c,operation_id=op,execution_id=ex,jti="a"*64,token=token,request_digest=digest,created_at="2026-12-13T00:00:00Z")
    c.commit()
    c.close()

    @contextmanager
    def connection():
        conn=sqlite3.connect(db,timeout=10)
        conn.row_factory=sqlite3.Row
        conn.execute("PRAGMA foreign_keys=ON")
        conn.execute("PRAGMA busy_timeout=10000")
        try:
            yield conn
        finally:
            conn.close()

    original_get=t.get_pending_authorizations
    def synchronized_get(conn,limit=10):
        rows=original_get(conn,limit=limit)
        barrier.wait(timeout=10)
        return rows

    def fake_send(record):
        with send_lock:
            send_count[0]+=1
        return response

    with patch.object(t,"_connection",connection), \
         patch.object(t,"get_pending_authorizations",synchronized_get), \
         patch.object(t,"_send_record",fake_send), \
         patch.object(t.time,"time",return_value=100):
        with ThreadPoolExecutor(max_workers=2) as pool:
            futures=[pool.submit(t.send_pending_authorizations) for _ in range(2)]
            results=[f.result(timeout=20) for f in futures]

    c=sqlite3.connect(db)
    row=c.execute("SELECT status,COUNT(*) OVER() FROM firewall_authorization_outbox WHERE operation_id=?",(op,)).fetchone()
    print("WORKER_RESULTS",results)
    print("SEND_COUNT",send_count[0])
    print("FINAL_STATUS",row[0] if row else None)
    print("ROW_COUNT",row[1] if row else 0)
    c.close()
' 
