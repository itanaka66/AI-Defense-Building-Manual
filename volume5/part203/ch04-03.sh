# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 4: Running Each Once
# Run on: VM 230
# Script 3 of chapter 4 in this part

python3 -c 'import sqlite3; c=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",uri=True,timeout=5); print("integrity_check:",c.execute("PRAGMA integrity_check").fetchone()[0]); [(print(t, c.execute("SELECT count(*) FROM "+t).fetchone()[0])) for t in ("firewall_authorization_outbox","firewall_claim_outbox","firewall_lifecycle","firewall_lifecycle_events")]; c.close()'
