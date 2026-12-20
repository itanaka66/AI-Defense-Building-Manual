# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 206 — Chapter 1: Request Format and Expiry
# Run on: LXC401
# Script 4 of chapter 1 in this part

python3 -c 'import sqlite3,time; c=sqlite3.connect("file:/var/lib/firewall-executor-test/data/state.db?mode=ro",uri=True); r=c.execute("SELECT operation_id,created_at,expires_at,status,request_digest FROM operations WHERE operation_id=?",( "44444444-4444-4444-8444-444444444444",)).fetchone(); print("record:",r); print("remaining_seconds:",r[2]-int(time.time()) if r else None); c.close()'
