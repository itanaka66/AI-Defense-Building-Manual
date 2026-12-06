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
