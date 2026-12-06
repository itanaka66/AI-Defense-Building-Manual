pct exec 109 -- bash -c '
echo "===== POSTGRESQL CONNECTION LOG SETTINGS ====="
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT name, setting, context, source, pending_restart
FROM pg_settings
WHERE name IN (
  '\''log_connections'\'',
  '\''log_disconnections'\'',
  '\''log_line_prefix'\'',
  '\''logging_collector'\''
)
ORDER BY name;
"
'
