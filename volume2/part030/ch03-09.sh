# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 3: Applying the Fix
# Section: 3.2 There Is No PostgreSQL Connection Log
# Run on: VM 220
# Script 9 of chapter 3 in this part

stat -c 'ALERT_FILE_SIZE=%s MODIFIED=%y INODE=%i' /var/ossec/logs/alerts/alerts.json && journalctl -u wazuh-collector.service --since "2026-11-21 11:09:11 UTC" --no-pager
