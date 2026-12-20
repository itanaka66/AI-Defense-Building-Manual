# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 2: Checking What to Watch for in Production
# Section: 2.2 The Production DB
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check integrity of the production DB
# Changes: none (read-only)

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("integrity_check =",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_check =",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
