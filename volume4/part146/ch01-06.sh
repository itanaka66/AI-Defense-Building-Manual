# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 1: Authentication and Permission Tests
# Section: 1.5 No Records Added to the DB
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check DB state and principal records after the production authentication tests
# Changes: none (read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); c.row_factory=sqlite3.Row; tables=["analysis_runs","audit_logs","action_approvals","action_proposals"]; exec("for t in tables:\n rows=c.execute(\"SELECT COUNT(*) AS n FROM \\\"\"+t+\"\\\"\").fetchone(); print(t,\"COUNT:\",rows[\"n\"])\n cols=[r[1] for r in c.execute(\"PRAGMA table_info(\\\"\"+t+\"\\\")\")]\n if \"actor_principal_id\" in cols: print(t,\"ACTOR_PRINCIPALS:\",[r[0] for r in c.execute(\"SELECT DISTINCT actor_principal_id FROM \\\"\"+t+\"\\\" WHERE actor_principal_id IS NOT NULL\")])\n if \"executor_principal_id\" in cols: print(t,\"EXECUTOR_PRINCIPALS:\",[r[0] for r in c.execute(\"SELECT DISTINCT executor_principal_id FROM \\\"\"+t+\"\\\" WHERE executor_principal_id IS NOT NULL\")])"); c.close()'
