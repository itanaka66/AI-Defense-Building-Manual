# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 3: Checking
# Section: 3.1 Invalid Authorizations and Existing Operations
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); print("operations:",c.execute("SELECT COUNT(*) FROM operations").fetchone()[0]); print("audit_events:",c.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]); c.close()'
