# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 3: An End-to-End Test with a Temporary DB
# Section: 3.2 Getting the Same Table Layout as Production
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c '
import sqlite3
c = sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro", uri=True)
for table in ("operations", "audit_events", "execution_claims"):
    row = c.execute("SELECT sql FROM sqlite_master WHERE type=\"table\" AND name=?", (table,)).fetchone()
    print("=== " + table + " ===")
    print(row[0] if row else "ABSENT")
    if row:
        for col in c.execute("PRAGMA table_info(" + table + ")"):
            print("COLUMN", col[1], col[2], "NOTNULL=" + str(col[3]), "PK=" + str(col[5]))
c.close()
'
