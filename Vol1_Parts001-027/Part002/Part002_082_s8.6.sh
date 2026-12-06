pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT sourcefile, sourceline, name, setting, applied, error
FROM pg_file_settings
WHERE name = '\''log_connections'\''
   OR error IS NOT NULL
ORDER BY sourcefile, sourceline;
"
'
