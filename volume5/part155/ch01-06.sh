# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.4 The Dedicated Account Cannot Read It
# Run on: LXC401
# Script 6 of chapter 1 in this part

sudo -u firewall-executor python3 -c 'import sqlite3; p="/var/lib/firewall-executor/state.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print(c.execute("PRAGMA user_version").fetchone()); c.close()'
