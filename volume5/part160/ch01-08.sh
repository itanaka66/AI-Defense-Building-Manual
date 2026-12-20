# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.4 Confirming That the Transaction Continues
# Run on: VM 230
# Script 8 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'import sqlite3; from app.services.firewall_authorization_outbox import initialize_schema; c=sqlite3.connect(":memory:"); c.execute("CREATE TABLE execution_records(execution_id TEXT PRIMARY KEY)"); c.execute("BEGIN IMMEDIATE"); assert c.in_transaction; initialize_schema(c); assert c.in_transaction, "Transaction was implicitly committed"; names={r[0] for r in c.execute("SELECT name FROM sqlite_master WHERE type IN (\"table\",\"index\")")}; assert {"firewall_authorization_outbox","idx_firewall_authorization_outbox_status"} <= names; c.rollback(); print("PASS: schema initialized without committing caller transaction")'
