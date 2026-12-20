# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 12: Automatic Start and Auditing the Collected Data
# Section: 12.2 Auditing Collection Counts and Gaps
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 12 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    rule_id,
    rule_level,
    rule_description,
    COUNT(*) AS event_count,
    COUNT(*) FILTER (
        WHERE srcip IS NOT NULL
    ) AS events_with_srcip,
    COUNT(DISTINCT agent_id) AS affected_agents
FROM incident.alert_events
GROUP BY
    rule_id,
    rule_level,
    rule_description
ORDER BY
    rule_level DESC,
    event_count DESC,
    rule_id;
"
