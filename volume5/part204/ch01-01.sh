# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 204 — Chapter 1: Checking the Tables in the Production DB
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c 'import sys,sqlite3,importlib; sys.path.insert(0,"/usr/local/libexec"); m=importlib.import_module("firewall_authorization_db"); print("module_import: PASS"); print("db_path:",m.DB_PATH); c=sqlite3.connect("file:/var/lib/firewall-executor/state.db?mode=ro",uri=True,timeout=5); c.execute("PRAGMA query_only=ON"); print("integrity:",c.execute("PRAGMA integrity_check").fetchone()[0]); print("tables:",[r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" ORDER BY name")]); c.close()'
