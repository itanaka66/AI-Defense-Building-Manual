# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 1: Creating the State DB
# Section: 1.6 Saving the Empty DB
# Run on: LXC401
# Script 11 of chapter 1 in this part

python3 -c 'import sqlite3; a=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True); b=sqlite3.connect("file:/var/backups/nftables/firewall-executor-state.db.prebackup?mode=ro",uri=True); q="SELECT type,name,sql FROM sqlite_master WHERE name NOT LIKE \"sqlite_%\" ORDER BY type,name"; print("schema_match:",a.execute(q).fetchall()==b.execute(q).fetchall()); print("metadata_match:",a.execute("SELECT * FROM metadata ORDER BY key").fetchall()==b.execute("SELECT * FROM metadata ORDER BY key").fetchall()); print("operations_match:",a.execute("SELECT * FROM operations").fetchall()==b.execute("SELECT * FROM operations").fetchall()); print("audit_match:",a.execute("SELECT * FROM audit_events").fetchall()==b.execute("SELECT * FROM audit_events").fetchall()); a.close(); b.close()'
