# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 210 — Chapter 4: Running Through to Execution Start over Real SSH
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 -c 'import sqlite3,json; c=sqlite3.connect("file:/var/lib/firewall-executor-test/data/state.db?mode=ro",uri=True); c.row_factory=sqlite3.Row; op="c02e2736-75c1-499b-8d3d-9780b8d64d5c"; print("OPERATION",dict(c.execute("SELECT * FROM operations WHERE operation_id=?",(op,)).fetchone() or {})); r=c.execute("SELECT * FROM execution_claims WHERE operation_id=?",(op,)).fetchone(); print("CLAIM",dict(r) if r else None); rows=c.execute("SELECT event_id,event_type,event_at,actor,details_json FROM audit_events WHERE operation_id=? ORDER BY event_id",(op,)).fetchall(); print("EVENTS"); [print(dict(x)) for x in rows]'
