# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the audit_logs schema and the NULL constraint of the principal column in the shadow DB
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; p="/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db"; c=sqlite3.connect(p); print("\n".join(map(str, c.execute("PRAGMA table_info(audit_logs)").fetchall()))); c.close()'
