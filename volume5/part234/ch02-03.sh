# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 2: Applying to Production
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:data/ai-defense.db?mode=ro",uri=True); print("CLAIM_STATUS",c.execute("SELECT status,COUNT(*) FROM firewall_claim_outbox GROUP BY status ORDER BY status").fetchall()); print("CLAIM_NOTIFICATION_STATUS",c.execute("SELECT status,COUNT(*) FROM firewall_claim_notification_outbox GROUP BY status ORDER BY status").fetchall()); print("UNKNOWN_DUE_CANDIDATES",c.execute("SELECT COUNT(*) FROM firewall_claim_outbox WHERE status=\"unknown\" AND attempted_at IS NOT NULL AND julianday(attempted_at)<=julianday(\"now\", \"-60 seconds\")").fetchone()[0]); print("RECOVERY_CANDIDATES",c.execute("SELECT COUNT(*) FROM firewall_claim_outbox WHERE status=\"recovery_required\"").fetchone()[0]); c.close()'
