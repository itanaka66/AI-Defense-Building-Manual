# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 3: Data Contents
# Section: 3.1 Malformed Values and Duplicates
# Run on: postgresql
# Script 1 of chapter 3 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) FILTER (WHERE rule_level < 0 OR rule_level > 16) AS invalid_rule_levels,
    COUNT(*) FILTER (WHERE srcport < 0 OR srcport > 65535) AS invalid_source_ports,
    COUNT(*) FILTER (WHERE jsonb_typeof(mitre) <> 'object') AS invalid_mitre_objects,
    COUNT(*) FILTER (WHERE cardinality(rule_groups) = 0) AS empty_rule_groups,
    COUNT(*) FILTER (WHERE event_timestamp > now() + interval '5 minutes') AS future_events,
    COUNT(*) FILTER (WHERE ingested_at < event_timestamp) AS negative_ingestion_lag,
    ROUND(
        EXTRACT(EPOCH FROM (now() - MAX(ingested_at)))::numeric,
        2
    ) AS latest_ingestion_age_seconds,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        3
    ) AS avg_ingestion_lag_seconds
FROM incident.alert_events;
"
