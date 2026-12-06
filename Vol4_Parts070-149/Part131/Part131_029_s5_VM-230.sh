# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check integrity of the shadow DB backup from before the executor principal was added
# Changes: none (SQLite read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db"; c=sqlite3.connect("file:"+p+"?mode=ro", uri=True); print("integrity_check:", c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_check:", c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
