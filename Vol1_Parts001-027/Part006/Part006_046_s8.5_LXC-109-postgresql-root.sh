sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS inserted_after_restart,
    COUNT(DISTINCT event_id) AS unique_events,
    COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_excess,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS latest_ingested
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-18 20:54:31+00';
"
