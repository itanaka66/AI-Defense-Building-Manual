# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 3: Confirming in PostgreSQL
# Run on: postgresql
# Script 1 of chapter 3 in this part

psql -d security_workbench -X -P pager=off -c "
SELECT
    COUNT(*) AS events_last_30m,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS latest_event
FROM incident.alert_events
WHERE event_timestamp >= NOW() - INTERVAL '30 minutes';
"
