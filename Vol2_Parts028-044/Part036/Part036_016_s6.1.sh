sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'data_directory',
    'archive_mode',
    'archive_command',
    'archive_timeout',
    'wal_level'
)
ORDER BY name;
"
