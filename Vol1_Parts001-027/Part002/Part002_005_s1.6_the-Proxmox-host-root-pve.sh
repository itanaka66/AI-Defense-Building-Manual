pct exec 109 -- sudo -u postgres psql -X -At -c "
SELECT name || '=' || setting
FROM pg_settings
WHERE name IN (
  'logging_collector',
  'log_destination',
  'log_statement',
  'log_min_messages',
  'log_min_error_statement',
  'log_line_prefix',
  'log_connections',
  'log_disconnections',
  'log_directory',
  'log_filename'
)
ORDER BY name;
"
