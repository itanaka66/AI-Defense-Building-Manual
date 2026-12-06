sudo -u postgres psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(event_id) AS nonnull_event_ids,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_excess,
    COUNT(*) FILTER (WHERE event_id IS NULL) AS null_event_ids,
    COUNT(*) FILTER (WHERE ingested_at IS NULL) AS null_ingested_at,
    COUNT(*) FILTER (WHERE rule_id IS NULL) AS null_rule_ids,
    COUNT(*) FILTER (WHERE agent_id IS NULL) AS null_agent_ids,
    COUNT(*) FILTER (WHERE rule_level IS NULL) AS null_rule_levels
FROM incident.alert_events;
"
