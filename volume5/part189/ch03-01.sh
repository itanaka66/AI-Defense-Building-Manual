# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 3: An End-to-End Test with a Temporary DB
# Section: 3.1 Checking the Production DB
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
import sqlite3
from pathlib import Path
p = Path("/var/lib/firewall-executor/state.db")
c = sqlite3.connect("file:" + str(p) + "?mode=ro", uri=True)
tables = {r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\"")}
print("execution_claims_table=" + ("PRESENT" if "execution_claims" in tables else "ABSENT"))
print("operations_table=" + ("PRESENT" if "operations" in tables else "ABSENT"))
print("integrity=" + c.execute("PRAGMA integrity_check").fetchone()[0])
c.close()
'
