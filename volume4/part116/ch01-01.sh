# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 1: The DB Migration of the Execution Records
# Section: 1.1 The Migration Processing
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the number of execution records and foreign key integrity in the shadow DB
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c "import sqlite3; c=sqlite3.connect('data/ai-defense-shadow.db'); print('execution_records:', c.execute('SELECT COUNT(*) FROM execution_records').fetchone()[0]); print('foreign_key_violations:', c.execute('PRAGMA foreign_key_check').fetchall()); c.close()"
