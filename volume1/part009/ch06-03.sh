# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.2 Counts and Severity
# Run on: LXC 109 postgresql (root)
# Script 3 of chapter 6 in this part

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    COUNT(*) AS total_events,
    MIN(event_timestamp) AS oldest_event,
    MAX(event_timestamp) AS newest_event,
    COUNT(*) FILTER (WHERE event_timestamp > now() - interval '1 hour') AS last_1h,
    COUNT(*) FILTER (WHERE event_timestamp > now() - interval '24 hours') AS last_24h
 FROM incident.alert_events;"

echo
echo "=== EVENT COUNTS BY RULE LEVEL ==="
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT rule_level, COUNT(*) AS event_count
 FROM incident.alert_events
 GROUP BY rule_level
 ORDER BY rule_level DESC;"
