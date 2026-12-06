pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SHOW config_file;
SELECT name, setting, applied, error, sourcefile, sourceline
FROM pg_file_settings
WHERE name IN ('\''log_connections'\'', '\''log_disconnections'\'')
ORDER BY name, sourceline;
"
'
