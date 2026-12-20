# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 3: Tightening File Permissions
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify SQLite integrity of the shadow DB
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"; c=sqlite3.connect("file:"+p+"?mode=ro", uri=True); print("integrity_check:", c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_violations:", len(c.execute("PRAGMA foreign_key_check").fetchall())); c.close()'
