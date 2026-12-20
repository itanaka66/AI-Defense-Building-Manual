# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 3: Data Contents
# Section: 3.2 Ingestion Delay by Period
# Run on: postgresql
# Script 2 of chapter 3 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
WITH classified AS (
    SELECT
        CASE
            WHEN ingested_at >= now() - interval '30 minutes' THEN 'last_30m'
            WHEN ingested_at >= now() - interval '24 hours' THEN 'last_24h'
            ELSE 'older'
        END AS ingestion_period,
        EXTRACT(EPOCH FROM (ingested_at - event_timestamp)) AS lag_seconds
    FROM incident.alert_events
)
SELECT
    ingestion_period,
    COUNT(*) AS records,
    ROUND(AVG(lag_seconds)::numeric, 2) AS avg_lag_seconds,
    ROUND(percentile_cont(0.50) WITHIN GROUP (ORDER BY lag_seconds)::numeric, 2) AS median_lag_seconds,
    ROUND(percentile_cont(0.95) WITHIN GROUP (ORDER BY lag_seconds)::numeric, 2) AS p95_lag_seconds,
    ROUND(MAX(lag_seconds)::numeric, 2) AS max_lag_seconds
FROM classified
GROUP BY ingestion_period
ORDER BY CASE ingestion_period
    WHEN 'last_30m' THEN 1
    WHEN 'last_24h' THEN 2
    ELSE 3
END;
"
