# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 3: The Test-Only Executor and DB
# Section: 3.3 Creating the Test DB
# Run on: LXC401
# Script 4 of chapter 3 in this part

 /usr/bin/python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); c.execute("PRAGMA query_only=ON"); print("--- CREATE SQL ---"); rows=c.execute("SELECT name,sql FROM sqlite_master WHERE type IN (\"table\",\"index\",\"trigger\") AND tbl_name IN (\"operations\",\"audit_events\") ORDER BY type,name").fetchall(); [print("NAME:",n,"\nSQL:",sql) for n,sql in rows]; print("--- FOREIGN KEYS ---"); [(print("TABLE",t),[print(r) for r in c.execute("PRAGMA foreign_key_list("+t+")")]) for t in ("operations","audit_events")]; c.close()'
