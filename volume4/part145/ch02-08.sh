# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.4 Migration Results
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the actual audit_logs schema and the existing token names and scopes
# Changes: none (read-only; secret values are not shown)

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",uri=True); print("audit_logs columns:",[r[1] for r in c.execute("PRAGMA table_info(audit_logs)")]); print("tokens:",c.execute("SELECT name,scopes,principal_id FROM api_tokens ORDER BY name").fetchall()); c.close()'
