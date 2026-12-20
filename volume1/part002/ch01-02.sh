# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.2 Checking the Log File and Logging Parameters
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 1 in this part

pct exec 109 -- bash -c '
echo "===== POSTGRESQL LOG FILES ====="
ls -lah /var/log/postgresql/

echo "===== POSTGRESQL LOG FILE TYPES ====="
file /var/log/postgresql/* 2>/dev/null || true

echo "===== RECENT POSTGRESQL JOURNAL ====="
journalctl -u postgresql@17-main --no-pager -n 30

echo "===== POSTGRESQL LOGGING PARAMETERS ====="
runuser -u postgres -- psql -X -At -c "
SHOW log_line_prefix;
SHOW log_connections;
SHOW log_disconnections;
SHOW log_min_messages;
SHOW data_directory;
SHOW config_file;
"
'
