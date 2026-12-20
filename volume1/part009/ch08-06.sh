# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 8: Measuring the Ingestion Delay Again
# Section: 8.3 The Delay over the Last 15 Minutes
# Run on: LXC 109 postgresql (root)
# Script 6 of chapter 8 in this part

psql -X -h 127.0.0.1 -U dbadmin \
  -d security_workbench -W -c "
WITH recent AS (
    SELECT
        EXTRACT(EPOCH FROM (ingested_at - event_timestamp))
            AS delay_seconds
    FROM incident.alert_events
    WHERE ingested_at >= NOW() - INTERVAL '15 minutes'
)
SELECT
    COUNT(*) AS total_events,
    COUNT(*) FILTER (
        WHERE delay_seconds < 0
    ) AS negative_delay_events,
    ROUND(AVG(delay_seconds)::numeric, 2) AS avg_delay_seconds,
    ROUND(
        percentile_cont(0.50)
        WITHIN GROUP (ORDER BY delay_seconds)::numeric, 2
    ) AS p50_delay_seconds,
    ROUND(
        percentile_cont(0.95)
        WITHIN GROUP (ORDER BY delay_seconds)::numeric, 2
    ) AS p95_delay_seconds,
    ROUND(MAX(delay_seconds)::numeric, 2) AS max_delay_seconds
FROM recent;
"
