sudo -u postgres psql -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events;
"
