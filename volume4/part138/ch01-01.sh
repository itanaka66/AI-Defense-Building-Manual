# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 1: Token CLI Audit and the Shadow DB
# Section: 1.2 Applying the Migration to the Shadow DB
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the audit_logs schema and the NULL constraint of the principal column in the shadow DB
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"; c=sqlite3.connect(p); print("\n".join(map(str, c.execute("PRAGMA table_info(audit_logs)").fetchall()))); c.close()'
