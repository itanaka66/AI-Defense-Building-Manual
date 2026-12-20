# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.2 Auditing Collection Counts and Gaps
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 12 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    COUNT(*) AS total_events,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS latest_event,
    MAX(ingested_at) AS latest_ingested_at,
    COUNT(*) FILTER (
        WHERE rule_level >= 12
    ) AS high_severity_events,
    COUNT(*) FILTER (
        WHERE srcip IS NOT NULL
    ) AS events_with_srcip,
    COUNT(*) FILTER (
        WHERE agent_id IS NULL OR agent_name IS NULL
    ) AS missing_agent,
    COUNT(*) FILTER (
        WHERE rule_description IS NULL
    ) AS missing_description
FROM incident.alert_events;
"
