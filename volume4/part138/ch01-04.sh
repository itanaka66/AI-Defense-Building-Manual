# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 1: Token CLI Audit and the Shadow DB
# Section: 1.2 Applying the Migration to the Shadow DB
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the audit column and foreign key integrity in the shadow DB
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"; c=sqlite3.connect(p); cols=[r[1] for r in c.execute("PRAGMA table_info(audit_logs)")]; violations=c.execute("PRAGMA foreign_key_check").fetchall(); print("actor_principal_id_present=", "actor_principal_id" in cols); print("foreign_key_violations=", len(violations)); print("integrity_check=", c.execute("PRAGMA integrity_check").fetchone()[0]); c.close()'
