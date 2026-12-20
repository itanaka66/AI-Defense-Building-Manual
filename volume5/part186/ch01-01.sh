# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 186 — Chapter 1: Checking the Production DB
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && .test-venv/bin/python -c 'import sqlite3; p="/opt/ai-defense-manager/data/ai-defense.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); c.row_factory=sqlite3.Row; print("integrity:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("execution_records:",[dict(r) for r in c.execute("SELECT status,COUNT(*) AS count FROM execution_records GROUP BY status ORDER BY status")]); print("authorization_outbox:",[dict(r) for r in c.execute("SELECT status,COUNT(*) AS count FROM firewall_authorization_outbox GROUP BY status ORDER BY status")]); c.close()'
