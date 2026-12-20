# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.3 What the Concentrated Events Were
# Run on: LXC 109 postgresql (root)
# Script 7 of chapter 6 in this part

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
"SELECT
    date_trunc('minute', ingested_at) AS ingestion_minute,
    COUNT(*) AS events,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS last_ingested
 FROM incident.alert_events
 WHERE event_timestamp >= timestamptz '2026-11-20 04:40:00+00'
   AND event_timestamp <  timestamptz '2026-11-20 04:45:00+00'
   AND rule_level = 7
 GROUP BY 1
 ORDER BY 1;"
