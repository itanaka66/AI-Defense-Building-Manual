# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the number of execution records and foreign key integrity in the shadow DB
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c "import sqlite3; c=sqlite3.connect('data/ai-defense-shadow.db'); print('execution_records:', c.execute('SELECT COUNT(*) FROM execution_records').fetchone()[0]); print('foreign_key_violations:', c.execute('PRAGMA foreign_key_check').fetchall()); c.close()"
