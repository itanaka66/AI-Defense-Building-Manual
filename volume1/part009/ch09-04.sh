# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 9: The Cause of a Flood of Events and the Fix
# Section: 9.2 Breakdown of 40704
# Run on: LXC 109 postgresql (root)
# Script 4 of chapter 9 in this part

psql -X -P pager=off -h 127.0.0.1 -U dbadmin \
  -d security_workbench -W -c "
SELECT
    agent_name,
    COUNT(*) AS events,
    ROUND(
        percentile_cont(0.50)
        WITHIN GROUP (
            ORDER BY EXTRACT(EPOCH FROM (ingested_at - event_timestamp))
        )::numeric, 2
    ) AS p50_delay_seconds,
    ROUND(
        percentile_cont(0.95)
        WITHIN GROUP (
            ORDER BY EXTRACT(EPOCH FROM (ingested_at - event_timestamp))
        )::numeric, 2
    ) AS p95_delay_seconds,
    ROUND(
        MAX(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        2
    ) AS max_delay_seconds,
    MAX(event_timestamp) AS last_event
FROM incident.alert_events
WHERE rule_id = 40704
  AND ingested_at >= NOW() - INTERVAL '15 minutes'
GROUP BY agent_name
ORDER BY events DESC;
"
