sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (
        WHERE event_id LIKE 'step33020e-%'
    ) AS remaining_test_events,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events;
"
