# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.2 Fixing How the Table Definition Is Split
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
import sqlite3
from app.services.firewall_claim_outbox import initialize_schema
c=sqlite3.connect(":memory:")
c.row_factory=sqlite3.Row
c.execute("PRAGMA foreign_keys=ON")
c.execute("CREATE TABLE firewall_authorization_outbox (operation_id TEXT PRIMARY KEY, request_digest TEXT NOT NULL, status TEXT NOT NULL)")
c.commit()
c.execute("BEGIN IMMEDIATE")
initialize_schema(c)
print("tables:", [r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name")])
print("columns:", [r["name"] for r in c.execute("PRAGMA table_info(firewall_claim_outbox)")])
print("foreign_keys:", [tuple(r) for r in c.execute("PRAGMA foreign_key_list(firewall_claim_outbox)")])
print("integrity:", c.execute("PRAGMA integrity_check").fetchone()[0])
c.rollback()
'
