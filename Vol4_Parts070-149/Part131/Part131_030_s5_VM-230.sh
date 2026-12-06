# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check SQLite integrity of the current shadow DB
# Changes: none (SQLite read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"; c=sqlite3.connect("file:"+p+"?mode=ro",uri=True); print("integrity_check:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_check:",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
