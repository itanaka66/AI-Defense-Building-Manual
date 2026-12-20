# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.3 What the Concentrated Events Were
# Run on: LXC 109 postgresql (root)
# Script 6 of chapter 6 in this part

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    COUNT(*) AS events,
    MIN(event_timestamp) AS first_event_time,
    MAX(event_timestamp) AS last_event_time,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS last_ingested_at,
    ROUND(AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric, 2) AS avg_delay_seconds,
    ROUND(MAX(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric, 2) AS max_delay_seconds
 FROM incident.alert_events
 WHERE event_timestamp >= timestamptz '2026-11-20 04:40:00+00'
   AND event_timestamp <  timestamptz '2026-11-20 04:45:00+00'
   AND rule_level = 7;"
