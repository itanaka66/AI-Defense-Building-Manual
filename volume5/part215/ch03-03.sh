# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 215 — Chapter 3: The Real inspect
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor-test/data/state.db?mode=ro",uri=True); print("OPERATION:",c.execute("SELECT status FROM operations WHERE operation_id=?",("a22205ce-a682-4819-af6a-c0b789ac5489",)).fetchone()); print("AUDIT_EVENTS:",c.execute("SELECT COUNT(*) FROM audit_events WHERE operation_id=?",("a22205ce-a682-4819-af6a-c0b789ac5489",)).fetchone()); c.close()'
