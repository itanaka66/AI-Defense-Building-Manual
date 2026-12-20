# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 8: Measuring the Ingestion Delay Again
# Section: 8.3 The Delay over the Last 15 Minutes
# Run on: LXC 109 postgresql (root)
# Script 7 of chapter 8 in this part

psql -X -h 127.0.0.1 -U dbadmin \
  -d security_workbench -W -c "
SELECT
    date_trunc('minute', ingested_at) AS ingest_minute,
    COUNT(*) AS events,
    COUNT(*) FILTER (WHERE rule_level >= 8) AS high_level,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        2
    ) AS avg_delay_seconds,
    ROUND(
        MAX(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        2
    ) AS max_delay_seconds
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '15 minutes'
GROUP BY 1
ORDER BY 1 DESC;
"
