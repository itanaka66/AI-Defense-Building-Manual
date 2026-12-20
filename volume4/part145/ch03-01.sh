# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 3: Assigning Principal IDs
# Section: 3.1 Looking for a Basis for the Assignment
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: investigate principal-related information and audit history in the DB
# Changes: none (read-only; secret information is not shown)

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",uri=True); c.row_factory=sqlite3.Row; print("principal-related schema:"); [(print(r["name"],[x["name"] for x in c.execute("PRAGMA table_info("+r["name"]+")")])) for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" AND (sql LIKE \"%principal%\" OR name LIKE \"%principal%\")")]; print("audit actor history:"); [print(dict(r)) for r in c.execute("SELECT actor,action,target_type,target_id,actor_principal_id,reason FROM audit_logs ORDER BY occurred_at")]; c.close()'
