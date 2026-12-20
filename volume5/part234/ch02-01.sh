# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 2: Applying to Production
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python -c 'import sqlite3; from app.services.firewall_claim_notification import initialize_schema; p="data/ai-defense.db"; c=sqlite3.connect(p,timeout=10); c.execute("PRAGMA foreign_keys=ON"); c.execute("BEGIN IMMEDIATE"); initialize_schema(c); c.commit(); print("CLAIM_NOTIFICATION_SCHEMA_APPLIED"); print("TABLES",c.execute("SELECT name FROM sqlite_master WHERE type IN (\"table\",\"index\") AND name LIKE \"firewall_claim_notification%\" ORDER BY name").fetchall()); print("INTEGRITY",c.execute("PRAGMA integrity_check").fetchone()[0]); print("FOREIGN_KEYS",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()'
