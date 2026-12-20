# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 1: Backup Before the Migration
# Section: 1.3 Verifying the Backup
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the SQLite integrity of the created backup
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/backups/ai-defense-manager/daily/ai-defense-pre-migration-20261201T061125Z.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("integrity_check:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_violations:",len(c.execute("PRAGMA foreign_key_check").fetchall())); c.close()'
