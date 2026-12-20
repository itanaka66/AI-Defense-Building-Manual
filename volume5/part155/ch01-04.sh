# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.3 Checking the Constraints
# Run on: LXC401
# Script 4 of chapter 1 in this part

python3 -c 'import sqlite3; p="/var/lib/firewall-executor/state.db"; c=sqlite3.connect(p); c.execute("PRAGMA foreign_keys=ON"); c.execute("BEGIN"); tests=[("foreign_key", "INSERT INTO audit_events(operation_id,event_type,event_at,actor,details_json) VALUES (?,?,?,?,?)",("missing","test",1,"test","{}")),("json_check","INSERT INTO audit_events(operation_id,event_type,event_at,actor,details_json) VALUES (?,?,?,?,?)",("missing","test",1,"test","{"))]; exec("for name,sql,args in tests:\n try:\n  c.execute(sql,args); print(name, \"UNEXPECTED_PASS\")\n except sqlite3.IntegrityError as e: print(name, \"REJECTED\", str(e))\n except sqlite3.Error as e: print(name, \"SQL_ERROR\", str(e))"); c.rollback(); c.close()'
