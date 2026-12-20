# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 3: Assigning Principal IDs
# Section: 3.3 Verifying the Assignment
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: verify the principal ID assignment and SQLite integrity
# Changes: none (read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("INTEGRITY:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("FOREIGN_KEY_VIOLATIONS:",len(c.execute("PRAGMA foreign_key_check").fetchall())); rows=c.execute("SELECT name,scopes,principal_id FROM api_tokens ORDER BY name").fetchall(); [print("TOKEN:",r[0],"SCOPES:",r[1],"PRINCIPAL:",r[2]) for r in rows]; c.close()'
