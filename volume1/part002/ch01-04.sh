# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.5 Checking the Rotation Method and Log Output Method
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 1 in this part

pct exec 109 -- bash -c '
echo "===== POSTGRESQL LOGROTATE ====="
cat /etc/logrotate.d/postgresql-common 2>/dev/null

echo "===== POSTGRESQL LOGGING CONFIG ====="
grep -nE "^[[:space:]]*#?[[:space:]]*(logging_collector|log_destination|log_statement|log_min_messages|log_line_prefix|log_connections|log_disconnections|syslog_facility|syslog_ident)" \
  /etc/postgresql/17/main/postgresql.conf

echo "===== RSYSLOG STATUS ====="
systemctl is-active rsyslog 2>/dev/null || true

echo "===== LOG FILE OWNERSHIP ====="
stat -c "%U:%G %a %n" /var/log/postgresql/postgresql-17-main.log
'
