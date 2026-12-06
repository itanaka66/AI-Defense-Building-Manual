sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MAX(event_timestamp) AS latest_event_timestamp,
    MAX(ingested_at) AS latest_ingested_at,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '15 minutes'
    ) AS ingested_last_15m
FROM incident.alert_events;
"
