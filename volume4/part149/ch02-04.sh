# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 149 — Chapter 2: Wazuh Integration and Dependency Monitoring
# Section: 2.2 Dependency Monitoring and the Notification Worker
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Account: root (DB connection as the ai-defense user)
# Purpose: check the state and count of the notification queue
# Changes: none (read-only)
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import sqlite3; c=sqlite3.connect("file:/opt/ai-defense-manager/data/ai-defense.db?mode=ro",uri=True); print("columns:",[r[1] for r in c.execute("PRAGMA table_info(notification_outbox)")]); print("total:",c.execute("SELECT COUNT(*) FROM notification_outbox").fetchone()[0]); print("by_status:",c.execute("SELECT status,COUNT(*) FROM notification_outbox GROUP BY status").fetchall()); c.close()'
