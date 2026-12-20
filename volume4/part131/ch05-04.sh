# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 5: Checking the Shadow DB Backup
# Run on: VM 230
# Script 4 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare tables and row counts of the current shadow DB and the backup DB
# Changes: none (SQLite read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; paths={"current":"/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db","backup":"/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db"}; 
for label,path in paths.items():
 c=sqlite3.connect("file:"+path+"?mode=ro",uri=True); tables=[r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type='\''table'\'' AND name NOT LIKE '\''sqlite_%'\'' ORDER BY name")]; print("\n== "+label+" =="); 
 for table in tables:
  count=c.execute("SELECT COUNT(*) FROM \""+table.replace("\"","\"\"")+"\"").fetchone()[0]; print(table,count)
 c.close()'
