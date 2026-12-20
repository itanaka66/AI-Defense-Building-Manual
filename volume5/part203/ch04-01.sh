# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 4: Running Each Once
# Run on: VM 230
# Script 1 of chapter 4 in this part

python3 -c 'import sqlite3; p="file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro"; c=sqlite3.connect(p,uri=True,timeout=5); names=[r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\" AND name LIKE \"%firewall%\" ORDER BY name")]; print("--- FIREWALL TABLES ---"); [(print(n, "rows=", c.execute("SELECT count(*) FROM \""+n.replace("\"","\"\"")+"\"").fetchone()[0])) for n in names]; c.close()' ; printf '\n--- TIMER ENABLEMENT ---\n' ; systemctl is-enabled ai-defense-firewall-authorization-transport.timer ai-defense-firewall-claim-transport.timer 2>&1
