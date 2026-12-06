sudo -u postgres psql -X -P pager=off -d security_workbench -c "
SELECT
    COUNT(*) AS db_rows,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MIN(event_timestamp) AS earliest_event,
    MAX(event_timestamp) AS latest_event,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS last_ingested
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 15:15:10.963+00'
  AND event_timestamp <= TIMESTAMPTZ '2026-11-18 20:31:14.188+00';
"
