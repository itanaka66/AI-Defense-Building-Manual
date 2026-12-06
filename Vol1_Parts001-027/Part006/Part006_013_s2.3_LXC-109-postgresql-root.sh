sudo -u postgres psql -X -P pager=off -d security_workbench -c "
SELECT
    event_id,
    event_timestamp,
    ingested_at,
    rule_id,
    agent_id
FROM incident.alert_events
WHERE event_id IN (
    '1795033806.3121490',
    '1795033806.3122882',
    '1795033806.3123268'
)
ORDER BY event_timestamp, event_id;
"
