# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.2 Counts and Severity
# Run on: LXC 109 postgresql (root)
# Script 5 of chapter 6 in this part

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    date_bin(interval '5 minutes', event_timestamp, timestamptz '2000-01-01 00:00:00+00') AS time_bucket,
    COUNT(*) AS total,
    COUNT(*) FILTER (WHERE rule_level >= 8) AS level_8_plus,
    COUNT(*) FILTER (WHERE rule_level = 7) AS level_7,
    COUNT(*) FILTER (WHERE rule_level = 5) AS level_5,
    COUNT(*) FILTER (WHERE rule_level <= 4) AS level_4_or_lower
 FROM incident.alert_events
 WHERE event_timestamp > now() - interval '1 hour'
 GROUP BY 1
 ORDER BY 1 DESC;"
