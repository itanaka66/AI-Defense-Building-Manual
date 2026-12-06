pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'incident'
  AND table_name = 'alert_events'
ORDER BY ordinal_position;
"
