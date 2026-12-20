# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 4: Running Each Once
# Run on: VM 230
# Script 5 of chapter 4 in this part

sudo python3 -c 'import sqlite3; c=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",uri=True,timeout=5); print("integrity_check:",c.execute("PRAGMA integrity_check").fetchone()[0]); [(print(t, c.execute("SELECT count(*) FROM "+t).fetchone()[0])) for t in ("firewall_authorization_outbox","firewall_claim_outbox","firewall_lifecycle","firewall_lifecycle_events")]; c.close()' && for unit in ai-defense-firewall-authorization-transport.service ai-defense-firewall-claim-transport.service; do printf '\n--- %s ---\n' "$unit"; systemctl show "$unit" -p Result -p ExecMainStatus -p ActiveState; done && printf '\n--- TIMERS ---\n' && systemctl is-enabled ai-defense-firewall-authorization-transport.timer ai-defense-firewall-claim-transport.timer 2>&1
