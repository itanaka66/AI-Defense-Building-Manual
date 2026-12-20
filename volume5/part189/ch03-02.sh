# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 3: An End-to-End Test with a Temporary DB
# Section: 3.1 Checking the Production DB
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -c '
import sqlite3
c = sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro", uri=True)
rows = c.execute("SELECT operation_id, status FROM operations ORDER BY rowid DESC LIMIT 5").fetchall()
print("authorization_records=" + str(len(rows)))
for operation_id, status in rows:
    print("operation_id=" + operation_id + " status=" + status)
c.close()
'
