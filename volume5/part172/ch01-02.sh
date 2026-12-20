# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 1: Registration on LXC401
# Section: 1.2 Registering Concurrently from Five Processes
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c '
import sys
import tempfile
import sqlite3
import uuid
import time
import multiprocessing
from pathlib import Path

sys.path.insert(0, "/usr/local/libexec")

def worker(db_path, payload, now, queue):
    import firewall_authorization_db as db
    db.DB_PATH = db_path
    try:
        result = db.register_authorization(payload, now=now)
        queue.put(("SUCCESS", result["status"]))
    except Exception as exc:
        queue.put(("ERROR", type(exc).__name__, str(exc)))

with tempfile.TemporaryDirectory(prefix="fw-race-test-") as tmp:
    db_path = str(Path(tmp) / "race.db")
    c = sqlite3.connect(db_path)
    c.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY,
        ip TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(status IN
          ("authorized","active","expired","failed","recovery_required","revoked")),
        approval_id TEXT NOT NULL,
        audit_id TEXT NOT NULL,
        request_digest TEXT NOT NULL UNIQUE,
        authorization_jti TEXT NOT NULL UNIQUE,
        CHECK(expires_at > created_at)
    );
    CREATE TABLE audit_events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_id TEXT NOT NULL REFERENCES operations(operation_id),
        event_type TEXT NOT NULL,
        event_at INTEGER NOT NULL,
        actor TEXT NOT NULL,
        details_json TEXT NOT NULL CHECK(json_valid(details_json))
    );
    CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL);
    """)
    c.commit()
    c.close()

    now = int(time.time())
    payload = {
        "version": 1,
        "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": str(uuid.uuid4()),
        "jti": uuid.uuid4().hex,
        "approval_id": "race-approval",
        "audit_id": "race-audit",
        "ip": "8.8.8.8",
        "ttl": 300,
        "issued_at": now,
        "token_expires_at": now + 60,
        "block_expires_at": now + 300,
        "effective_expires_at": now + 300,
    }

    ctx = multiprocessing.get_context("fork")
    queue = ctx.Queue()
    workers = [
        ctx.Process(target=worker, args=(db_path, payload, now, queue))
        for _ in range(5)
    ]

    for p in workers:
        p.start()
    for p in workers:
        p.join(10)

    for p in workers:
        if p.is_alive():
            p.terminate()
            p.join()

    results = []
    while not queue.empty():
        results.append(queue.get())

    c = sqlite3.connect(db_path)
    print("WORKER_RESULTS", results)
    print("EXIT_CODES", [p.exitcode for p in workers])
    print("OPERATIONS", c.execute("SELECT count(*) FROM operations").fetchone()[0])
    print("AUDIT_EVENTS", c.execute("SELECT count(*) FROM audit_events").fetchone()[0])
    c.close()
'
