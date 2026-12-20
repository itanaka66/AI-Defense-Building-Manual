# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 206 — Chapter 1: Request Format and Expiry
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c 'import sqlite3; p="/var/lib/firewall-executor-test/data/state.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); c.row_factory=sqlite3.Row; print("--- OPERATIONS ---"); [print(dict(r)) for r in c.execute("SELECT operation_id,ip,created_at,expires_at,status,request_digest FROM operations")]; print("--- CLAIM TABLE ---"); print(c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" AND name=\"execution_claims\"").fetchall()); print("--- INTEGRITY ---",c.execute("PRAGMA integrity_check").fetchone()[0]); print("--- FK ---",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
