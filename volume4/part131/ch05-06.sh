# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 5: Checking the Shadow DB Backup
# Run on: VM 230
# Script 6 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the values of common execution_records columns in the current and pre-migration DBs
# Changes: none (SQLite read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; paths={"current":"/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db","backup":"/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.pre-executor-principal.db"}; cols=["execution_id","proposal_id","executor_id","action_type","target_ip","ttl_seconds","status","claimed_at","started_at","completed_at"]; data={};
for label,path in paths.items():
 c=sqlite3.connect("file:"+path+"?mode=ro",uri=True); data[label]=c.execute("SELECT "+",".join(cols)+" FROM execution_records ORDER BY execution_id").fetchall(); c.close()
print("Records match on common columns:",data["current"]==data["backup"]); print("current:",data["current"]); print("backup:",data["backup"])'
