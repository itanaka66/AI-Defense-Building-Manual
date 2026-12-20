# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 9: The Cause of a Flood of Events and the Fix
# Section: 9.1 Counts per Rule
# Run on: LXC 109 postgresql (root)
# Script 1 of chapter 9 in this part

psql -X -P pager=off -h 127.0.0.1 -U dbadmin \
  -d security_workbench -W -c "
SELECT
    rule_id,
    rule_level,
    COUNT(*) AS event_count,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event
FROM incident.alert_events
WHERE event_timestamp >= NOW() - INTERVAL '24 hours'
GROUP BY rule_id, rule_level
ORDER BY event_count DESC
LIMIT 20;
"
