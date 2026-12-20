# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 2: AI Analysis Test
# Section: 2.2 DB Records
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Account: root (DB connection as ai-defense)
# Purpose: check DB row counts after this API test
# Changes: none (SQLite read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro"; c=sqlite3.connect(p,uri=True); tables=("analysis_runs","analysis_evidence","action_proposals","action_approvals","execution_records","execution_verifications","audit_logs"); [(print(t, c.execute("SELECT COUNT(*) FROM "+t).fetchone()[0])) for t in tables]; c.close()'
