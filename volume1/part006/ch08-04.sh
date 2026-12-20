# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 8: Auditing Ingestion After the Restart
# Section: 8.4 Ingestion Counts per Five Minutes
# Run on: LXC 109 postgresql (root)
# Script 4 of chapter 8 in this part

sudo -u postgres psql -X -d security_workbench -c "
SELECT
    date_bin(
        INTERVAL '5 minutes',
        ingested_at,
        TIMESTAMPTZ '2000-01-01 00:00:00+00'
    ) AS interval_start,
    COUNT(*) AS event_count,
    MIN(ingested_at) AS first_ingested,
    MAX(ingested_at) AS last_ingested
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '1 hour'
GROUP BY 1
ORDER BY 1;
"
