# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.5 Settings and Contents
# Run on: LXC401
# Script 8 of chapter 1 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); print("journal_mode:",c.execute("PRAGMA journal_mode").fetchone()[0]); print("synchronous:",c.execute("PRAGMA synchronous").fetchone()[0]); print("foreign_keys:",c.execute("PRAGMA foreign_keys").fetchone()[0]); print("quick_check:",c.execute("PRAGMA quick_check").fetchone()[0]); c.close()'
