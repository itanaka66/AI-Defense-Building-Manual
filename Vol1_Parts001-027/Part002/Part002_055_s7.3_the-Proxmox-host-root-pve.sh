pct exec 109 -- runuser -u postgres -- \
  psql -X -d postgres -P pager=off -c "
SELECT
  name,
  setting,
  context,
  source
FROM pg_settings
WHERE name IN (
  'log_connections',
  'log_line_prefix',
  'log_hostname',
  'logging_collector',
  'log_destination'
)
ORDER BY name;
"
