# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.2 Auditing Collection Counts and Gaps
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 12 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    agent_id,
    agent_name,
    COUNT(*) AS event_count,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS latest_event,
    COUNT(*) FILTER (
        WHERE srcip IS NOT NULL
    ) AS events_with_srcip,
    COUNT(DISTINCT rule_id) AS distinct_rules
FROM incident.alert_events
GROUP BY agent_id, agent_name
ORDER BY event_count DESC;
"
