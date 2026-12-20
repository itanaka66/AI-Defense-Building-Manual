# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 4: Putting It Back
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 -c '
import ast, hashlib, sqlite3
from pathlib import Path
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
ast.parse(s)
print("executor_syntax=PASS")
print("verify_only_absent=" + str("verify_only" not in s))
print("authorize_present=" + str("    elif action == \"authorize\":" in s))
print("executor_sha256=" + hashlib.sha256(p.read_bytes()).hexdigest())
db = sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro", uri=True)
db.execute("PRAGMA query_only=ON")
print("production_db_integrity=" + db.execute("PRAGMA integrity_check").fetchone()[0])
print("production_db_operations=" + str(db.execute("SELECT COUNT(*) FROM operations").fetchone()[0]))
print("production_db_audit_events=" + str(db.execute("SELECT COUNT(*) FROM audit_events").fetchone()[0]))
db.close()
'
