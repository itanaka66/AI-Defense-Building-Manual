runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    date_trunc('minute', event_timestamp) AS minute,
    COUNT(*) AS events,
    COUNT(*) FILTER (WHERE rule_level >= 8) AS high_level_events,
    COUNT(*) FILTER (WHERE rule_level = 7) AS level_7_events,
    COUNT(*) FILTER (WHERE rule_level = 5) AS level_5_events
 FROM incident.alert_events
 WHERE event_timestamp > now() - interval '1 hour'
 GROUP BY 1
 ORDER BY 1 DESC
 LIMIT 15;"
