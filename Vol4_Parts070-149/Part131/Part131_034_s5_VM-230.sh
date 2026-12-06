# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check executor principal assignment in the current shadow DB
# Changes: none (SQLite read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print(c.execute("SELECT execution_id, executor_id, executor_principal_id, status FROM execution_records ORDER BY execution_id").fetchall()); c.close()'
