# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 4: Restarting the Service and Checking
# Section: 4.2 Confirming on the Production API
# Run on: VM 230
# Script 6 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Account: root (DB read as the ai-defense user)
# Purpose: check the principal records of the analyzing actor and the audit log actor
# Changes: none (SQLite read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro"; c=sqlite3.connect(p,uri=True); c.row_factory=sqlite3.Row; print("analysis_runs:",dict(c.execute("SELECT run_id, actor_principal_id FROM analysis_runs ORDER BY rowid DESC LIMIT 1").fetchone())); print("audit_logs:",dict(c.execute("SELECT action, target_type, actor_principal_id FROM audit_logs ORDER BY rowid DESC LIMIT 1").fetchone())); print("execution_records:",c.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0])'
