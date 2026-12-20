# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 1: Testing the Current DB Functions
# Run on: LXC401
# Script 3 of chapter 1 in this part

python3 - <<'PY'
import importlib.util
import pathlib
import sqlite3
import sys
import tempfile
import uuid

sys.path.insert(0, "/usr/local/libexec")
spec = importlib.util.spec_from_file_location(
    "firewall_authorization_db_test",
    "/usr/local/libexec/firewall_authorization_db.py"
)
DB = importlib.util.module_from_spec(spec)
spec.loader.exec_module(DB)

with tempfile.TemporaryDirectory(prefix="claim-schema-test-") as tmp:
    DB.DB_PATH = str(pathlib.Path(tmp) / "test.db")
    operation_id = str(uuid.uuid4())
    claim_id = str(uuid.uuid4())
    digest = "a" * 64

    with sqlite3.connect(DB.DB_PATH) as conn:
        conn.executescript("""
            CREATE TABLE operations (
                operation_id TEXT PRIMARY KEY,
                ip TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                expires_at INTEGER NOT NULL,
                status TEXT NOT NULL,
                approval_id TEXT NOT NULL,
                audit_id TEXT NOT NULL,
                request_digest TEXT NOT NULL,
                authorization_jti TEXT NOT NULL
            );
            CREATE TABLE audit_events (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                operation_id TEXT NOT NULL,
                event_type TEXT NOT NULL,
                event_at INTEGER NOT NULL,
                actor TEXT NOT NULL,
                details_json TEXT NOT NULL
            );
            CREATE TABLE execution_claims (
                operation_id TEXT,
                claim_id TEXT,
                request_digest TEXT,
                claimed_at INTEGER,
                lease_expires_at INTEGER
            );
        """)
        conn.execute(
            "INSERT INTO operations VALUES (?,?,?,?,?,?,?,?,?)",
            (operation_id, "203.0.113.10", 900, 2000,
             "authorized", "approval", "audit", digest, "jti")
        )

    print("MALFORMED_SCHEMA:")
    with sqlite3.connect(DB.DB_PATH) as conn:
        print(conn.execute(
            "SELECT sql FROM sqlite_master WHERE type='table' AND name='execution_claims'"
        ).fetchone()[0])
        print("INDEXES", conn.execute(
            "PRAGMA index_list(execution_claims)"
        ).fetchall())
        print("FOREIGN_KEYS", conn.execute(
            "PRAGMA foreign_key_list(execution_claims)"
        ).fetchall())

    try:
        result = DB.claim_execution(
            operation_id, digest, claim_id, lease_seconds=30, now=1000
        )
        print("CLAIM_RESULT", result)
        print("MALFORMED_SCHEMA_ACCEPTED")
    except Exception as exc:
        print("CLAIM_REJECTED", type(exc).__name__, str(exc))
PY
