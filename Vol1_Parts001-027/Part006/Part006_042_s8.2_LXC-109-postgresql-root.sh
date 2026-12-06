sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '1 hour'
    ) AS ingested_last_1h,
    COUNT(*) FILTER (
        WHERE ingested_at >= NOW() - INTERVAL '24 hours'
    ) AS ingested_last_24h,
    MAX(event_timestamp) AS latest_event_timestamp,
    MAX(ingested_at) AS latest_ingested_at,
    NOW() AS database_time
FROM incident.alert_events;
"
