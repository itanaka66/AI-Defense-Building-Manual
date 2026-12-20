# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.3 Auditing Consistency and Anomalous Values
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 12 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) FILTER (
        WHERE event_timestamp > now() + interval '5 minutes'
    ) AS future_timestamps,
    COUNT(*) FILTER (
        WHERE event_timestamp IS NULL
    ) AS null_timestamps,
    COUNT(*) FILTER (
        WHERE rule_id < 0 OR rule_level NOT BETWEEN 0 AND 16
    ) AS invalid_rule_values,
    COUNT(*) FILTER (
        WHERE srcport IS NOT NULL AND srcip IS NULL
    ) AS port_without_ip,
    COUNT(*) FILTER (
        WHERE ingested_at < event_timestamp - interval '1 day'
    ) AS ingestion_time_anomalies,
    COUNT(*) FILTER (
        WHERE agent_id IS NULL
           OR agent_name IS NULL
           OR rule_description IS NULL
    ) AS missing_required_fields
FROM incident.alert_events;
"
