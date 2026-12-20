# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 234 — Chapter 2: Applying to Production
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && systemctl is-enabled ai-defense-notification-worker.timer && systemctl is-active ai-defense-notification-worker.timer && ./venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:data/ai-defense.db?mode=ro",uri=True); print("INTEGRITY",c.execute("PRAGMA integrity_check").fetchone()[0]); print("CLAIM_NOTIFICATION",c.execute("SELECT status,COUNT(*) FROM firewall_claim_notification_outbox GROUP BY status").fetchall()); print("DEPENDENCY_NOTIFICATION",c.execute("SELECT status,COUNT(*) FROM notification_outbox GROUP BY status").fetchall()); print("FOREIGN_KEYS",c.execute("PRAGMA foreign_key_check").fetchall()); c.close()' && systemctl show ai-defense-notification-worker.service -p Result -p ExecMainStatus
