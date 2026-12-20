# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.4 Migration Results
# Run on: VM 230
# Script 7 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the production DB migration result and that existing data is kept
# Changes: none (read-only)

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); c.row_factory=sqlite3.Row; print("integrity_check:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_violations:",len(c.execute("PRAGMA foreign_key_check").fetchall())); tables=["audit_logs","analysis_runs","execution_records","execution_verifications","api_tokens"]; [(print(t, "rows=",c.execute("SELECT COUNT(*) FROM "+t).fetchone()[0], "columns=",",".join(r["name"] for r in c.execute("PRAGMA table_info("+t+")"))) ) for t in tables]; r=c.execute("SELECT COUNT(*) total, SUM(principal_id IS NULL) unassigned FROM api_tokens").fetchone(); print("api_tokens_total:",r["total"],"unassigned_principal:",r["unassigned"]); c.close()'
