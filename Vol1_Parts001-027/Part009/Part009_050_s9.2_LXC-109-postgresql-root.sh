psql -X -P pager=off -h 127.0.0.1 -U dbadmin \
  -d security_workbench -W -c "
SELECT
    agent_name,
    COUNT(*) AS total_events,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS last_ingested,
    COUNT(*) FILTER (
        WHERE ingested_at - event_timestamp > INTERVAL '5 minutes'
    ) AS delayed_over_5m,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        2
    ) AS avg_delay_seconds
FROM incident.alert_events
WHERE rule_id = 40704
  AND ingested_at >= NOW() - INTERVAL '24 hours'
GROUP BY agent_name
ORDER BY total_events DESC;
"
