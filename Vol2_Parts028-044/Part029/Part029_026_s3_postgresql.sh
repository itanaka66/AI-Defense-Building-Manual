psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS events_last_30m,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS latest_event
FROM incident.alert_events
WHERE event_timestamp >= NOW() - INTERVAL '30 minutes';
"
