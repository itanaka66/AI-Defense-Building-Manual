# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 5: Checking the Shadow DB Backup
# Run on: VM 230
# Script 5 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the execution_records column definitions of the current DB and the backup DB
# Changes: none (SQLite read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; paths={"current":"/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db","backup":"/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db"}; [(lambda c: (print("\n== "+label+" =="),print(*[(r[1],r[2],r[3],r[4],r[5]) for r in c.execute("PRAGMA table_info(execution_records)")],sep="\n"),c.close()))(sqlite3.connect("file:"+path+"?mode=ro",uri=True)) for label,path in paths.items()]'
