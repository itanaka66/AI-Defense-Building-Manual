# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 1: The Module That Creates the Tables
# Section: 1.2 Checking with a Temporary DB
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
import sqlite3
from app.services.firewall_lifecycle import initialize_schema

db=sqlite3.connect(":memory:")
db.execute("PRAGMA foreign_keys=ON")
db.execute("CREATE TABLE firewall_authorization_outbox(operation_id TEXT PRIMARY KEY)")
db.execute("BEGIN")
initialize_schema(db)
db.execute("INSERT INTO firewall_authorization_outbox VALUES (?)",("op-1",))
db.execute("INSERT INTO firewall_lifecycle VALUES (?,?,?,?,?,?)",("op-1","a"*64,"pending","t0","t0",None))
db.commit()

valid=("event-1","op-1",None,"pending","created","principal-1",None,"{}","t0")
db.execute("INSERT INTO firewall_lifecycle_events VALUES (?,?,?,?,?,?,?,?,?)",valid)
checks=[
 ("orphan",("event-orphan","missing",None,"pending","created","principal-1",None,"{}","t0")),
 ("bad_json",("event-json","op-1",None,"pending","created","principal-1",None,"{","t0")),
 ("empty_principal",("event-principal","op-1",None,"pending","created","",None,"{}","t0")),
 ("duplicate_id",valid),
]
for name,row in checks:
    try:
        db.execute("INSERT INTO firewall_lifecycle_events VALUES (?,?,?,?,?,?,?,?,?)",row)
        raise AssertionError(name+" unexpectedly accepted")
    except sqlite3.IntegrityError:
        pass
print("VALID_EVENT: PASS")
for name,_ in checks:
    print(name.upper()+": PASS")
db.close()
'
