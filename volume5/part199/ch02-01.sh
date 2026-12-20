# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 2: Building the Schema Check
# Section: 2.1 Confirming the Correct Schema
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 - <<'PY'
import sqlite3
import tempfile
import pathlib

with tempfile.TemporaryDirectory(prefix="claim-schema-reference-") as tmp:
    db = pathlib.Path(tmp) / "reference.db"
    with sqlite3.connect(db) as conn:
        conn.execute("CREATE TABLE operations (operation_id TEXT PRIMARY KEY)")
        conn.execute("""
            CREATE TABLE execution_claims (
                operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id),
                claim_id TEXT NOT NULL UNIQUE,
                request_digest TEXT NOT NULL,
                claimed_at INTEGER NOT NULL,
                lease_expires_at INTEGER NOT NULL,
                CHECK(lease_expires_at > claimed_at)
            )
        """)
        print("TABLE_INFO", conn.execute("PRAGMA table_info(execution_claims)").fetchall())
        print("INDEX_LIST", conn.execute("PRAGMA index_list(execution_claims)").fetchall())
        for row in conn.execute("PRAGMA index_list(execution_claims)").fetchall():
            print("INDEX_INFO", row[1], conn.execute(
                "PRAGMA index_info(" + repr(row[1]) + ")"
            ).fetchall())
        print("FOREIGN_KEYS", conn.execute("PRAGMA foreign_key_list(execution_claims)").fetchall())
        print("DDL", conn.execute(
            "SELECT sql FROM sqlite_master WHERE type='table' AND name='execution_claims'"
        ).fetchone()[0])
PY
