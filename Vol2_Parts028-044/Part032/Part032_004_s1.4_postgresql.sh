psql -d security_workbench -c "
SELECT
    COUNT(*) AS events_after_rotation,
    COUNT(DISTINCT event_id) AS distinct_event_ids,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-22 00:08:18+00';
"
