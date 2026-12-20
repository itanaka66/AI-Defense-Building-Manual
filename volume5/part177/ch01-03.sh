# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 1: The Module That Creates the Tables
# Section: 1.2 Checking with a Temporary DB
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
import sqlite3
from app.services.firewall_lifecycle import initialize_schema, FirewallLifecycleError

db = sqlite3.connect(":memory:")
db.execute("PRAGMA foreign_keys=ON")
db.execute("CREATE TABLE firewall_authorization_outbox (operation_id TEXT PRIMARY KEY)")
db.execute("BEGIN")
initialize_schema(db)
db.commit()
db.execute("BEGIN")
initialize_schema(db)
db.commit()

tables = {r[0] for r in db.execute("SELECT name FROM sqlite_master WHERE type=\"table\"")}
assert {"firewall_lifecycle", "firewall_lifecycle_events"} <= tables
assert db.execute("PRAGMA foreign_key_check").fetchall() == []

db.execute("BEGIN")
db.execute("INSERT INTO firewall_authorization_outbox VALUES (?)", ("op-1",))
db.execute("INSERT INTO firewall_lifecycle VALUES (?, ?, ?, ?, ?, ?)",
           ("op-1", "a"*64, "pending", "t0", "t0", None))
db.rollback()
assert db.execute("SELECT COUNT(*) FROM firewall_lifecycle").fetchone()[0] == 0

try:
    db.execute("BEGIN")
    db.execute("INSERT INTO firewall_authorization_outbox VALUES (?)", ("op-2",))
    db.execute("INSERT INTO firewall_lifecycle VALUES (?, ?, ?, ?, ?, ?)",
               ("op-2", "b"*64, "invalid", "t0", "t0", None))
    raise AssertionError("invalid status unexpectedly accepted")
except sqlite3.IntegrityError:
    db.rollback()

try:
    db.execute("BEGIN")
    initialize_schema(db)
    db.rollback()
    assert db.execute("SELECT COUNT(*) FROM sqlite_master WHERE type=\"table\" AND name=\"firewall_lifecycle\"").fetchone()[0] == 1
except Exception:
    db.rollback()
    raise

print("LIFECYCLE_TEMP_DB_SCHEMA: PASS")
print("IDEMPOTENCY: PASS")
print("FOREIGN_KEY_CHECK: PASS")
print("ROLLBACK_DATA: PASS")
print("STATUS_CHECK: PASS")
db.close()
'
