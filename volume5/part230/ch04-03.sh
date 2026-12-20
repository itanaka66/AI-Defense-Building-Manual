# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 4: Checking with the Production Key Pair
# Run on: VM 230
# Script 3 of chapter 4 in this part

/opt/ai-defense-manager/venv/bin/python3 -c 'import sqlite3; p="file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro"; c=sqlite3.connect(p,uri=True); print("DB_MODE=READ_ONLY"); tables={r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type=\"table\"")}; [(print("\n"+t),print("status | count"),*[print(f"{s} | {n}") for s,n in c.execute(f"SELECT status,COUNT(*) FROM {t} GROUP BY status ORDER BY status")]) for t in ("firewall_authorization_outbox","firewall_claim_outbox") if t in tables]; print("\nMISSING_TABLES="+",".join(t for t in ("firewall_authorization_outbox","firewall_claim_outbox") if t not in tables)); c.close()'
