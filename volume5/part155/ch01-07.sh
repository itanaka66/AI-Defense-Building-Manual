# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.5 Settings and Contents
# Run on: LXC401
# Script 7 of chapter 1 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); print("operations:",c.execute("SELECT COUNT(*) FROM operations").fetchone()[0]); print("audit_events:",c.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]); print("metadata:",c.execute("SELECT key,value FROM metadata ORDER BY key").fetchall()); c.close()'
