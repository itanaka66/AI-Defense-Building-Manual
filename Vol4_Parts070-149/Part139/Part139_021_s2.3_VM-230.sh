# Run on: ai-defense-manager VM
# Run as: root
# Purpose: SQLite integrity and foreign key check of the latest backup
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/backups/ai-defense-manager/daily/ai-defense-20261130T171533Z.db"; c=sqlite3.connect("file:"+p+"?mode=ro", uri=True); print("integrity_check:", c.execute("PRAGMA integrity_check").fetchone()[0]); print("foreign_key_check:", c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
