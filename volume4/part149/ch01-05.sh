# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 1: Tests by Area
# Section: 1.5 The Whole Suite and the DB
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Account: root (DB connection as the ai-defense user)
# Purpose: final check of production DB integrity and defensive execution records
# Changes: none (read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro"; c=sqlite3.connect(p,uri=True); print("integrity_check:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_violations:",len(c.execute("PRAGMA foreign_key_check").fetchall())); print("execution_records:",c.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0]); print("analysis_runs:",c.execute("SELECT COUNT(*) FROM analysis_runs").fetchone()[0]); c.close()'
