# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.2 Counts and Severity
# Run on: LXC 109 postgresql (root)
# Script 4 of chapter 6 in this part

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    date_trunc('minute', event_timestamp) AS minute,
    COUNT(*) AS events,
    COUNT(*) FILTER (WHERE rule_level >= 8) AS high_level_events,
    COUNT(*) FILTER (WHERE rule_level = 7) AS level_7_events,
    COUNT(*) FILTER (WHERE rule_level = 5) AS level_5_events
 FROM incident.alert_events
 WHERE event_timestamp > now() - interval '1 hour'
 GROUP BY 1
 ORDER BY 1 DESC
 LIMIT 15;"
