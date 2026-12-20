# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.2 Creating the DB
# Run on: LXC401
# Script 3 of chapter 1 in this part

stat -c '%A %a %U:%G %n' /var/lib/firewall-executor /var/lib/firewall-executor/state.db && python3 -c 'import sqlite3; p="/var/lib/firewall-executor/state.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("integrity:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_keys:",c.execute("PRAGMA foreign_key_check").fetchall()); print("user_version:",c.execute("PRAGMA user_version").fetchone()[0]); print("tables:",c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name").fetchall()); print("operations:",c.execute("PRAGMA table_info(operations)").fetchall()); c.close()'
