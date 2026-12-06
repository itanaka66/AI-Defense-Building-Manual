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
