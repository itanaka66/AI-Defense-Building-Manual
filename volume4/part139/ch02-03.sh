# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 2: Checking What to Watch for in Production
# Section: 2.2 The Production DB
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check integrity and main table structure of the production DB
# Changes: none (read-only)

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("integrity:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_violations:",len(c.execute("PRAGMA foreign_key_check").fetchall())); print("tables:"); [print(r[0]) for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name")]; c.close()'
