# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 2: AI Analysis Test
# Section: 2.2 DB Records
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Account: root (DB connection as ai-defense)
# Purpose: check the contents and status of the latest analysis, proposal and approval records
# Changes: none (SQLite read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",uri=True); c.row_factory=sqlite3.Row; tables=("analysis_runs","action_proposals","action_approvals","audit_logs"); [(print("\n"+t),print("columns:",[r["name"] for r in c.execute("PRAGMA table_info("+t+")")]),print("latest:",dict(c.execute("SELECT * FROM "+t+" ORDER BY rowid DESC LIMIT 1").fetchone() or {}))) for t in tables]; c.close()'
