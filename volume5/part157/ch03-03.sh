# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 157 — Chapter 3: Trying It with a Temporary DB
# Section: 3.3 The Production DB
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); print("OPERATIONS:",c.execute("SELECT count(*) FROM operations").fetchone()[0]); print("AUDIT_EVENTS:",c.execute("SELECT count(*) FROM audit_events").fetchone()[0]); print("INTEGRITY:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("FOREIGN_KEY_ERRORS:",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
